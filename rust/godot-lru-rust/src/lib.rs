use std::{
    collections::VecDeque,
    sync::{Arc, Mutex},
};

use clippy_godot_func_attributes::godot_api;
use godot::prelude::*;
use moka::{policy::EvictionPolicy, sync::Cache};
use uuid::Uuid;

struct MyExtension;

#[gdextension]
unsafe impl ExtensionLibrary for MyExtension {}

/// Metadata for a cache entry.
#[derive(Copy, Clone)]
struct Pack {
    cache_time_utc: i64,
    size_kb: i64,
}

/// LRU cache used internally by ButterflyVR for pack caching.
/// A pack is a single .epck (encrypted godot pck file) representing user uploaded content.
/// The cache automatically handles eviction once the cache reaches a specified size.
/// Several Callables are used to control the cache's behavior when saving, loading, or when a cache entry is evicted.
/// Saving and loading is not handles automatically. To save or load, call the save() and load() methods respectively.
/// Do not call the save_call or load_call Callables directly.
#[derive(GodotClass)]
#[class(no_init, base=RefCounted)]
struct LruCache {
    cache: Cache<Uuid, Pack>,
    #[var]
    save_call: Callable,
    #[var]
    load_call: Callable,
    #[var]
    on_destroy_call: Callable,
    destructor_queue: Arc<Mutex<VecDeque<Uuid>>>,
    base: Base<RefCounted>,
}

#[godot_api]
impl LruCache {
    /// Configures a new cache with the specified values.
    #[godot_func]
    fn new_cache(
        size_kb: i64,
        save_call: Callable,
        load_call: Callable,
        on_destroy_call: Callable,
    ) -> Gd<Self> {
        let queue = Arc::new(Mutex::new(VecDeque::new()));
        let queue2 = queue.clone();
        let cache: Cache<Uuid, Pack> = Cache::builder()
            .max_capacity(size_kb as u64)
            .initial_capacity(size_kb as usize / 1024)
            .weigher(|_, v: &Pack| v.size_kb as u32)
            .eviction_policy(EvictionPolicy::lru())
            .eviction_listener(move |k: Arc<Uuid>, _, _| {
                queue2.lock().unwrap().push_back(*k);
            })
            .build();
        Gd::from_init_fn(|base| Self {
            cache,
            save_call,
            load_call,
            on_destroy_call,
            destructor_queue: queue,
            base,
        })
    }

    #[godot_func]
    fn process_destroy_queue(&mut self) {
        while let Some(dropped) = self.destructor_queue.lock().unwrap().pop_front() {
            self.on_destroy_call
                .call(&[dropped.to_string().to_variant()]);
        }
    }

    #[godot_func]
    fn push_front(&mut self, uuid: String, cache_time_utc: i64, size_kb: i64) {
        let Ok(key) = Uuid::try_parse(&uuid) else {
            godot_error!("uuid was not a valid UUID");
            return;
        };
        self.cache.insert(
            key,
            Pack {
                cache_time_utc,
                size_kb,
            },
        );
    }

    #[godot_func]
    fn read(&mut self, uuid: String) -> Dictionary<GString, i64> {
        let Ok(key) = Uuid::try_parse(&uuid) else {
            godot_error!("uuid was not a valid UUID");
            return Dictionary::new();
        };
        if let Some(pack) = self.cache.get(&key) {
            let mut result = Dictionary::new();
            result.set("cache_time_utc", pack.cache_time_utc);
            result.set("size_kb", pack.size_kb);
            result
        } else {
            Dictionary::new()
        }
    }

    #[godot_func]
    fn pop(&mut self, uuid: String) {
        let Ok(key) = Uuid::try_parse(&uuid) else {
            godot_error!("uuid was not a valid UUID");
            return;
        };
        self.cache.invalidate(&key);
    }

    #[godot_func]
    fn save(&self) {
        let mut data: Dictionary<GString, AnyDictionary> = Dictionary::new();
        for (key, value) in self.cache.iter() {
            let mut sub: Dictionary<GString, i64> = Dictionary::new();
            sub.set("cache_time_utc", value.cache_time_utc);
            sub.set("size_kb", value.size_kb);
            data.set(&key.to_string(), sub.upcast_any_dictionary());
        }
        self.save_call.call(&[data.to_variant()]);
    }

    #[godot_func]
    fn load(&self) {
        let data = self.load_call.call(&[]);

        let Ok(data) = AnyDictionary::try_from_variant(&data) else {
            godot_error!("load_call callable did not return dictionary");
            return;
        };

        for (key, sub) in data.iter_shared() {
            let Ok(key) = String::try_from_variant(&key) else {
                godot_error!("key was not a string");
                return;
            };
            let Ok(key) = Uuid::try_parse(&key) else {
                godot_error!("key was not a valid UUID");
                return;
            };

            let Ok(sub) = AnyDictionary::try_from_variant(&sub) else {
                godot_error!("value was not a dictionary");
                return;
            };

            let Some(cache_time_utc) = sub.get("cache_time_utc") else {
                godot_error!("value did not contain cache_time_utc");
                return;
            };
            let Some(size_kb) = sub.get("size_kb") else {
                godot_error!("value did not contain size_kb");
                return;
            };

            let Ok(cache_time_utc) = i64::try_from_variant(&cache_time_utc) else {
                godot_error!("cache_time_utc was not an int");
                return;
            };
            let Ok(size_kb) = i64::try_from_variant(&size_kb) else {
                godot_error!("size_kb was not an int");
                return;
            };

            self.cache.insert(
                key,
                Pack {
                    cache_time_utc,
                    size_kb,
                },
            );
        }
    }
}
