//! FIF2 Format-Definition (Spec v3.3) – www.fif2.org
//! Spezifikation: https://fif2.org/fif2-spec.html
//! Alle Mehrbyte-Werte Little-Endian. Die Structs gelten direkt nur auf
//! Little-Endian-Systemen (x86, x64, ARM LE).
//! Einbinden z. B. mit: `#[path = "fif2format.rs"] mod fif2format;`
//!
//! ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany

#![allow(dead_code)]

// ---- Allgemein ----
pub const MAGIC: &[u8; 4] = b"FIF2";
pub const MAGIC_U32: u32 = 0x3246_4946; // 'F','I','F','2' als u32 LE
pub const VERSION_MAJOR: u8 = 3;
pub const VERSION_MINOR: u8 = 3;
pub const HEADER_SIZE: usize = 144;

// ---- Header-Offsets ----
pub mod offset {
    pub const MAGIC: usize = 0x00; // char[4]
    pub const VERSION_MAJOR: usize = 0x04; // u8
    pub const VERSION_MINOR: usize = 0x05; // u8
    pub const COMPRESSED: usize = 0x06; // u8
    pub const ENCRYPTED: usize = 0x07; // u8
    pub const FILE_SIZE: usize = 0x08; // u64
    pub const WIDTH: usize = 0x10; // u32
    pub const HEIGHT: usize = 0x14; // u32
    pub const BITS_PER_CHANNEL: usize = 0x18; // u8
    pub const COLOUR_MODEL: usize = 0x19; // u8
    pub const SUBSAMPLING: usize = 0x1A; // u8
    pub const CHROMA_MODE: usize = 0x1B; // u8
    pub const DC_BITS: usize = 0x1C; // u8
    pub const S_BITS: usize = 0x1D; // u8
    pub const DOMAIN_SHIFT: usize = 0x1E; // u8
    pub const CODING_FLAGS: usize = 0x1F; // u8
    pub const MIN_BLOCK: usize = 0x20; // u16
    pub const MAX_BLOCK: usize = 0x22; // u16
    pub const TILE_SIZE: usize = 0x24; // u32
    pub const DETAIL_OFFSET: usize = 0x28; // u64
    pub const SOURCE_WIDTH: usize = 0x30; // u32
    pub const SOURCE_HEIGHT: usize = 0x34; // u32
    pub const SOURCE_SCALE: usize = 0x38; // f64
    pub const THUMBNAIL_COUNT: usize = 0x40; // u8
    pub const COMPRESSION: usize = 0x41; // u8
    pub const ENCRYPTION: usize = 0x42; // u8
    pub const RESERVED1: usize = 0x43; // u8
    pub const REMARKS: usize = 0x44; // char[4]
    pub const CHUNK_COUNT: usize = 0x48; // u32
    pub const CHUNK_CRC: usize = 0x4C; // u32
    pub const CHUNK_SIZE: usize = 0x50; // u64
    pub const THUMBNAIL_SIZE: usize = 0x58; // u64
    pub const FIC_SIZE: usize = 0x60; // u64
    pub const RAW_SIZE: usize = 0x68; // u64
    pub const THUMBNAIL_CRC: usize = 0x70; // u32
    pub const FIC_CRC: usize = 0x74; // u32
    pub const RAW_CRC: usize = 0x78; // u32
    pub const RESERVED2: usize = 0x7C; // 16 Bytes
    pub const HEADER_CRC: usize = 0x8C; // u32, über 0x00–0x8B
}

// ---- Bits in compressed (0x06) und encrypted (0x07) ----
pub const SECTION_CHUNKS: u8 = 0x01;
pub const SECTION_THUMBNAILS: u8 = 0x02;
pub const SECTION_FIC: u8 = 0x04;
pub const SECTION_RAW: u8 = 0x08;

pub const CODING_PLANAR: u8 = 0x01;

// ---- Enums ----
#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ColourModel {
    Grey = 0,
    YCbCr = 3,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Subsampling {
    S444 = 0,
    S420 = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChromaMode {
    Shared = 0,
    FromLuma = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Compression {
    None = 0,
    Deflate = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Encryption {
    None = 0,
    Blowfish = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ValueType {
    Binary = 0,
    UInt = 1,
    Int = 2,
    Float = 3,
    Text = 4,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Symmetry {
    Identity = 0,
    Rot90 = 1,
    Rot180 = 2,
    Rot270 = 3,
    MirrorX = 4,
    Transpose = 5,
    MirrorY = 6,
    AntiTranspose = 7,
}

// ---- Chunk-Typen ----
pub const CHUNK_ENCO: &[u8; 4] = b"ENCO"; // Encoder-Informationen und Einstellungen
pub const CHUNK_ORGN: &[u8; 4] = b"ORGN"; // Informationen aus der Quelle
pub const CHUNK_DECO: &[u8; 4] = b"DECO"; // Decoder-Hinweise
pub const CHUNK_META: &[u8; 4] = b"META"; // Metadaten, nicht aus der Quelle
pub const CHUNK_TEXT: &[u8; 4] = b"TEXT"; // Freitext (z. B. Copyright)
pub const CHUNK_POST: &[u8; 4] = b"POST"; // Postprocessing-Informationen
pub const CHUNK_MISC: &[u8; 4] = b"MISC"; // Sonstiges

// ---- Feste Chunk-Namen: (Typ, Name, Value-Type) ----
pub const CHUNK_NAMES: &[(&str, &str, ValueType)] = &[
    ("ENCO", "encoder", ValueType::Text),
    ("ENCO", "credits", ValueType::Text),
    ("ENCO", "quality", ValueType::UInt),
    ("ENCO", "effort", ValueType::UInt),
    ("ORGN", "source_name", ValueType::Text),
    ("ORGN", "src_size", ValueType::UInt),
    ("ORGN", "camera_make", ValueType::Text),
    ("ORGN", "camera_model", ValueType::Text),
    ("ORGN", "lens", ValueType::Text),
    ("ORGN", "date_taken", ValueType::Text),
    ("ORGN", "exposure_time", ValueType::Float),
    ("ORGN", "f_number", ValueType::Float),
    ("ORGN", "iso", ValueType::UInt),
    ("ORGN", "focal_length", ValueType::Float),
    ("ORGN", "focal_35mm", ValueType::UInt),
    ("ORGN", "author", ValueType::Text),
    ("ORGN", "software", ValueType::Text),
    ("ORGN", "copyright", ValueType::Text),
    ("ORGN", "description", ValueType::Text),
    ("ORGN", "transfer", ValueType::Text),
    ("ORGN", "primaries", ValueType::Text),
    ("DECO", "deblock", ValueType::UInt),
    ("DECO", "iterations", ValueType::UInt),
    ("DECO", "epsilon", ValueType::Float),
];

// ---- Decoder-Standardwerte ----
pub const DEFAULT_DEBLOCK: u32 = 0;
pub const DEFAULT_ITERATIONS: u32 = 16;
pub const DEFAULT_EPSILON: f64 = 0.5;

// ---- Thumbnail-Formate und Raw-Codec ----
pub const THUMB_JPEG: &[u8; 4] = b"JPEG"; // definiert
pub const THUMB_PNG: &[u8; 4] = b"PNG "; // reserviert
pub const THUMB_WEBP: &[u8; 4] = b"WEBP"; // reserviert
pub const THUMB_AVIF: &[u8; 4] = b"AVIF"; // reserviert
pub const RAW_CODEC_NONE: &[u8; 4] = b"NONE";

// ---- Feste Größen ----
pub const THUMBNAIL_ENTRY_SIZE: usize = 26;
pub const CHUNK_FIXED_SIZE: usize = 19; // 4+1+2+8+4 ohne Name und Daten
pub const RAW_ENTRY_FIXED_SIZE: usize = 30; // 4+2+8+4+4+8 ohne Name, Metadaten, Daten

// ---- Grenzwerte ----
pub const MAX_DIMENSION: u32 = 1 << 20;
pub const BITS_PER_CHANNEL: u8 = 8;
pub const DC_BITS_MIN: u8 = 1;
pub const DC_BITS_MAX: u8 = 12;
pub const S_BITS_MIN: u8 = 1;
pub const S_BITS_MAX: u8 = 7;
pub const DOMAIN_SHIFT_MIN: u8 = 0;
pub const DOMAIN_SHIFT_MAX: u8 = 4;
pub const MIN_BLOCK_MIN: u16 = 2;
pub const MAX_BLOCK_MAX: u16 = 256;
pub const MAX_PIXELS: u64 = 456_785_920;

// ---- Header (144 Bytes) ----
#[repr(C)]
#[derive(Debug, Clone, Copy)]
pub struct Header {
    pub magic: [u8; 4],
    pub version_major: u8,
    pub version_minor: u8,
    pub compressed: u8,
    pub encrypted: u8,
    pub file_size: u64,
    pub width: u32,
    pub height: u32,
    pub bits_per_channel: u8,
    pub colour_model: u8,
    pub subsampling: u8,
    pub chroma_mode: u8,
    pub dc_bits: u8,
    pub s_bits: u8,
    pub domain_shift: u8,
    pub coding_flags: u8,
    pub min_block: u16,
    pub max_block: u16,
    pub tile_size: u32,
    pub detail_offset: u64,
    pub source_width: u32,
    pub source_height: u32,
    pub source_scale: f64,
    pub thumbnail_count: u8,
    pub compression: u8,
    pub encryption: u8,
    pub reserved1: u8,
    pub remarks: [u8; 4],
    pub chunk_count: u32,
    pub chunk_crc: u32,
    pub chunk_size: u64,
    pub thumbnail_size: u64,
    pub fic_size: u64,
    pub raw_size: u64,
    pub thumbnail_crc: u32,
    pub fic_crc: u32,
    pub raw_crc: u32,
    pub reserved2: [u8; 16],
    pub header_crc: u32,
}

// ---- Thumbnail-Verzeichniseintrag (26 Bytes, entry_length kann größer sein) ----
#[repr(C, packed)]
#[derive(Debug, Clone, Copy)]
pub struct ThumbnailEntry {
    pub entry_length: u16,
    pub format: [u8; 4],
    pub width: u32,
    pub height: u32,
    pub data_size: u64,
    pub data_crc: u32,
}

const _: () = assert!(core::mem::size_of::<Header>() == HEADER_SIZE);
const _: () = assert!(core::mem::size_of::<ThumbnailEntry>() == THUMBNAIL_ENTRY_SIZE);

// ---- Chunk-Layout (variabel, n = name_length, m = data_length) ----
//   0        char[4] type
//   4        u8      value_type
//   5        u16     name_length (n)
//   7        utf8    name
//   7+n      u64     data_length (m)
//   15+n     bytes   data
//   15+n+m   u32     crc (über type bis data)
//
// ---- Raw-Eintrag (variabel) ----
//   char[4] file_type, u16 name_length, utf8 file_name, u64 file_size,
//   char[4] file_codec ("NONE" = unverändert), u32 metadata_length,
//   utf8 metadata, u64 file_data_size, bytes data
