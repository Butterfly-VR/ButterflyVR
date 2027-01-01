//! Attribute macros that add the clippy `allow`s needed by functions exposed to Godot.
//!
//! godot-rust's `#[godot_api]` looks for a literal `#[func]` attribute on the items of
//! an `impl` block *before* any inner attribute macro gets expanded. An ordinary
//! attribute macro that emits `#[func]` would therefore run too late. To work around
//! that, this crate provides a drop-in replacement for `#[godot_api]` which rewrites
//! every `#[godot_func]` in the `impl` block and then forwards the result to
//! `godot::prelude::godot_api`.
//!
//! ```ignore
//! use clippy_godot_func_attributes::godot_api;
//!
//! #[godot_api]
//! impl MyClass {
//!     #[godot_func]
//!     fn foo(&mut self) {}
//!
//!     #[godot_func(virtual)]
//!     fn bar(&self) {}
//! }
//! ```

use proc_macro::TokenStream;
use proc_macro2::TokenStream as TokenStream2;
use quote::quote;
use syn::{Attribute, ImplItem, ItemImpl, Meta, parse_macro_input, parse_quote};

/// Marker attribute for functions exposed to Godot. Must be used inside an `impl`
/// block annotated with this crate's [`godot_api`].
///
/// `#[godot_func]` is replaced with:
///
/// ```ignore
/// #[func]
/// #[allow(clippy::needless_pass_by_ref_mut)]
/// #[allow(clippy::missing_const_for_fn)]
/// #[allow(clippy::needless_pass_by_value)]
/// ```
///
/// Arguments are forwarded to `#[func(...)]`, so `#[godot_func(virtual)]` becomes
/// `#[func(virtual)]` followed by the same `allow` attributes.
#[proc_macro_attribute]
pub fn godot_func(_args: TokenStream, item: TokenStream) -> TokenStream {
    let item = TokenStream2::from(item);
    quote! {
        ::core::compile_error!(
            "`#[godot_func]` must be used inside an `impl` block annotated with \
             `#[clippy_godot_func_attributes::godot_api]`"
        );
        #item
    }
    .into()
}

/// Drop-in replacement for `godot::prelude::godot_api` which expands every
/// `#[godot_func]` / `#[godot_func(...)]` inside the `impl` block (see [`godot_func`])
/// and then applies godot-rust's own `#[godot_api]` with the original arguments.
#[proc_macro_attribute]
pub fn godot_api(args: TokenStream, item: TokenStream) -> TokenStream {
    let args = TokenStream2::from(args);
    let mut item_impl = parse_macro_input!(item as ItemImpl);

    for impl_item in &mut item_impl.items {
        if let ImplItem::Fn(method) = impl_item {
            method.attrs = expand_attrs(std::mem::take(&mut method.attrs));
        }
    }

    quote! {
        #[::godot::prelude::godot_api(#args)]
        #item_impl
    }
    .into()
}

fn is_godot_func(attr: &Attribute) -> bool {
    attr.path()
        .segments
        .last()
        .is_some_and(|segment| segment.ident == "godot_func")
}

fn expand_attrs(attrs: Vec<Attribute>) -> Vec<Attribute> {
    let mut out = Vec::with_capacity(attrs.len());
    for attr in attrs {
        if !is_godot_func(&attr) {
            out.push(attr);
            continue;
        }

        let func: Attribute = match &attr.meta {
            Meta::List(list) => {
                let tokens = &list.tokens;
                parse_quote!(#[func(#tokens)])
            }
            _ => parse_quote!(#[func]),
        };
        out.push(func);
        out.push(parse_quote!(#[allow(clippy::needless_pass_by_ref_mut)]));
        out.push(parse_quote!(#[allow(clippy::missing_const_for_fn)]));
        out.push(parse_quote!(#[allow(clippy::needless_pass_by_value)]));
    }
    out
}
