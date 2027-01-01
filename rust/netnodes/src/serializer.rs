use crate::common::{BYTE, BYTES2, BYTES4, BYTES8, NetNodesBitVec};
use bitvec::{field::BitField, prelude::*};
use godot::prelude::*;

/// All possible ways a value can be encoded for the network.
#[derive(GodotConvert, Var, Export, PartialEq, Eq, Debug, Copy, Clone)]
#[godot(via = i64)]
pub enum NetworkedValueTypes {
    End,
    Nil,
    Bool,
    Unsigned8,
    Unsigned16,
    Signed64,
    Float32,
    Vector3,
    String,
    ByteArray,
}

pub fn decode_with_known_type(
    data: &BitSlice<u64>,
    pointer: &mut usize,
    object_type: NetworkedValueTypes,
) -> Option<Variant> {
    match object_type {
        NetworkedValueTypes::End => None,
        NetworkedValueTypes::Nil => Some(Variant::nil()),
        NetworkedValueTypes::Bool => {
            if *pointer + 1 > data.len() {
                return None;
            }
            let data = Some(data[*pointer].to_variant());
            *pointer += 1;
            data
        }
        NetworkedValueTypes::Unsigned8 => {
            if *pointer + BYTE > data.len() {
                return None;
            }
            let data = Some(data[*pointer..*pointer + BYTE].load_le::<u8>().to_variant());
            *pointer += BYTE;
            data
        }
        NetworkedValueTypes::Unsigned16 => {
            if *pointer + BYTES2 > data.len() {
                return None;
            }
            let data = Some(
                data[*pointer..*pointer + BYTES2]
                    .load_le::<u16>()
                    .to_variant(),
            );
            *pointer += BYTES2;
            data
        }
        NetworkedValueTypes::Signed64 => {
            if *pointer + BYTES8 > data.len() {
                return None;
            }
            let data = Some(
                data[*pointer..*pointer + BYTES8]
                    .load_le::<i64>()
                    .to_variant(),
            );
            *pointer += BYTES8;
            data
        }
        NetworkedValueTypes::Float32 => {
            if *pointer + BYTES4 > data.len() {
                return None;
            }
            let data = Some(
                f32::from_ne_bytes(
                    data[*pointer..*pointer + BYTES4]
                        .load_le::<u32>()
                        .to_ne_bytes(),
                )
                .to_variant(),
            );
            *pointer += BYTES4;
            data
        }
        NetworkedValueTypes::Vector3 => {
            if *pointer + (BYTES4 * 3) > data.len() {
                return None;
            }
            let x = f32::from_ne_bytes(
                data[*pointer..*pointer + BYTES4]
                    .load_le::<u32>()
                    .to_ne_bytes(),
            );
            *pointer += BYTES4;
            let y = f32::from_ne_bytes(
                data[*pointer..*pointer + BYTES4]
                    .load_le::<u32>()
                    .to_ne_bytes(),
            );
            *pointer += BYTES4;
            let z = f32::from_ne_bytes(
                data[*pointer..*pointer + BYTES4]
                    .load_le::<u32>()
                    .to_ne_bytes(),
            );
            *pointer += BYTES4;
            Some(Vector3::new(x, y, z).to_variant())
        }
        NetworkedValueTypes::String => {
            if *pointer + BYTES4 > data.len() {
                return None;
            }
            let length = data[*pointer..*pointer + BYTES4].load_le::<u32>() as usize;
            *pointer += BYTES4;
            if *pointer + (length * BYTE) <= data.len() {
                let result = Some(
                    str::from_utf8(
                        &data[*pointer..*pointer + (length * BYTE)]
                            .chunks_exact(BYTE)
                            .map(BitField::load_le::<u8>)
                            .collect::<Vec<u8>>(),
                    )
                    .unwrap_or("")
                    .to_variant(),
                );
                *pointer += length * BYTE;
                return result;
            }
            None
        }

        NetworkedValueTypes::ByteArray => {
            if *pointer + BYTES4 > data.len() {
                return None;
            }
            let length = data[*pointer..*pointer + BYTES4].load_le::<u32>() as usize;
            *pointer += BYTES4;
            if *pointer + (length * BYTE) <= data.len() {
                let result = Some(
                    data[*pointer..*pointer + (length * BYTE)]
                        .chunks_exact(BYTE)
                        .map(BitField::load_le::<u8>)
                        .collect::<Vec<u8>>()
                        .to_variant(),
                );
                *pointer += length * BYTE;
                return result;
            }
            None
        }
    }
}

pub fn encode_with_known_type(
    object: &Variant,
    object_type: NetworkedValueTypes,
) -> NetNodesBitVec {
    match object_type {
        NetworkedValueTypes::End | NetworkedValueTypes::Nil => BitVec::new(),
        NetworkedValueTypes::Bool => {
            let value: bool = bool::from_variant(object);
            let mut bitvec = BitVec::with_capacity(1);
            bitvec.push(value);
            bitvec
        }
        NetworkedValueTypes::Unsigned8 => {
            let value = u8::from_variant(object);
            let mut bitvec = BitVec::with_capacity(BYTE);
            bitvec.extend(value.view_bits::<Lsb0>());
            bitvec
        }
        NetworkedValueTypes::Unsigned16 => {
            let value = u16::from_variant(object);
            let mut bitvec = BitVec::with_capacity(BYTES2);
            bitvec.extend(value.view_bits::<Lsb0>());
            bitvec
        }
        NetworkedValueTypes::Signed64 => {
            let value = i64::from_variant(object).cast_unsigned();
            let mut bitvec = BitVec::with_capacity(BYTES8);
            bitvec.extend(value.view_bits::<Lsb0>());
            bitvec
        }
        NetworkedValueTypes::Float32 => {
            let value: u32 = u32::from_ne_bytes(f32::from_variant(object).to_ne_bytes());
            let mut bitvec = BitVec::with_capacity(BYTES4);
            bitvec.extend(value.view_bits::<Lsb0>());
            bitvec
        }
        NetworkedValueTypes::Vector3 => {
            let vector = Vector3::from_variant(object);
            let mut bitvec = BitVec::with_capacity(BYTES4 * 3);
            let x = u32::from_ne_bytes(vector.x.to_ne_bytes());
            bitvec.extend(x.view_bits::<Lsb0>());
            let y = u32::from_ne_bytes(vector.y.to_ne_bytes());
            bitvec.extend(y.view_bits::<Lsb0>());
            let z = u32::from_ne_bytes(vector.z.to_ne_bytes());
            bitvec.extend(z.view_bits::<Lsb0>());
            bitvec
        }
        NetworkedValueTypes::String => {
            let string = String::from_variant(object);
            let length = u32::try_from(string.len()).unwrap();
            let mut bitvec = BitVec::with_capacity(BYTES4 + (BYTE * length as usize));
            bitvec.extend(length.view_bits::<Lsb0>());
            for char in string.bytes() {
                bitvec.extend(char.view_bits::<Lsb0>());
            }
            bitvec
        }
        NetworkedValueTypes::ByteArray => {
            let bytes = PackedByteArray::from_variant(object).to_vec();
            let length = u32::try_from(bytes.len()).unwrap();
            let mut bitvec = BitVec::with_capacity(BYTES4 + (BYTE * length as usize));
            bitvec.extend(length.view_bits::<Lsb0>());
            for byte in bytes {
                bitvec.extend(byte.view_bits::<Lsb0>());
            }
            bitvec
        }
    }
}
