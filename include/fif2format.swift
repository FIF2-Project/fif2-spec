/*
 * FIF2 Format-Definition (Spec v3.3) – www.fif2.org
 * Spezifikation: https://fif2.org/fif2-spec.html
 * Alle Mehrbyte-Werte Little-Endian. Swift garantiert kein festes Struct-Layout,
 * daher Offsets statt Struct. Lesen z. B. mit
 *   let width = data.withUnsafeBytes { UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: FIF2.Offset.width, as: UInt32.self)) }
 *
 * ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
 */

public enum FIF2 {

    // ---- Allgemein ----
    public static let magic        = "FIF2"
    public static let magicU32: UInt32 = 0x3246_4946   // 'F','I','F','2' als u32 LE
    public static let versionMajor: UInt8 = 3
    public static let versionMinor: UInt8 = 3
    public static let headerSize   = 144

    // ---- Header-Offsets ----
    public enum Offset {
        public static let magic          = 0x00  // char[4]
        public static let versionMajor   = 0x04  // u8
        public static let versionMinor   = 0x05  // u8
        public static let compressed     = 0x06  // u8
        public static let encrypted      = 0x07  // u8
        public static let fileSize       = 0x08  // u64
        public static let width          = 0x10  // u32
        public static let height         = 0x14  // u32
        public static let bitsPerChannel = 0x18  // u8
        public static let colourModel    = 0x19  // u8
        public static let subsampling    = 0x1A  // u8
        public static let chromaMode     = 0x1B  // u8
        public static let dcBits         = 0x1C  // u8
        public static let sBits          = 0x1D  // u8
        public static let domainShift    = 0x1E  // u8
        public static let codingFlags    = 0x1F  // u8
        public static let minBlock       = 0x20  // u16
        public static let maxBlock       = 0x22  // u16
        public static let tileSize       = 0x24  // u32
        public static let detailOffset   = 0x28  // u64
        public static let sourceWidth    = 0x30  // u32
        public static let sourceHeight   = 0x34  // u32
        public static let sourceScale    = 0x38  // f64
        public static let thumbnailCount = 0x40  // u8
        public static let compression    = 0x41  // u8
        public static let encryption     = 0x42  // u8
        public static let reserved1      = 0x43  // u8
        public static let remarks        = 0x44  // char[4]
        public static let chunkCount     = 0x48  // u32
        public static let chunkCrc       = 0x4C  // u32
        public static let chunkSize      = 0x50  // u64
        public static let thumbnailSize  = 0x58  // u64
        public static let ficSize        = 0x60  // u64
        public static let rawSize        = 0x68  // u64
        public static let thumbnailCrc   = 0x70  // u32
        public static let ficCrc         = 0x74  // u32
        public static let rawCrc         = 0x78  // u32
        public static let reserved2      = 0x7C  // 16 Bytes
        public static let headerCrc      = 0x8C  // u32, über 0x00–0x8B
    }

    // ---- Thumbnail-Verzeichniseintrag (26 Bytes, entryLength kann größer sein) ----
    public enum ThumbnailEntry {
        public static let entryLength = 0   // u16
        public static let format      = 2   // char[4]
        public static let width       = 6   // u32
        public static let height      = 10  // u32
        public static let dataSize    = 14  // u64
        public static let dataCrc     = 22  // u32
        public static let size        = 26
    }

    // ---- Bits in compressed (0x06) und encrypted (0x07) ----
    public enum SectionBit {
        public static let chunks: UInt8     = 0x01
        public static let thumbnails: UInt8 = 0x02
        public static let fic: UInt8        = 0x04
        public static let raw: UInt8        = 0x08
    }

    public static let codingPlanar: UInt8 = 0x01

    // ---- Enums ----
    public enum ColourModel: UInt8 { case grey = 0, ycbcr = 3 }
    public enum Subsampling: UInt8 { case s444 = 0, s420 = 1 }
    public enum ChromaMode: UInt8  { case shared = 0, fromLuma = 1 }
    public enum Compression: UInt8 { case none = 0, deflate = 1 }
    public enum Encryption: UInt8  { case none = 0, blowfish = 1 }

    public enum ValueType: UInt8 {
        case binary = 0
        case uint   = 1
        case int    = 2
        case float  = 3
        case text   = 4
    }

    public enum Symmetry: UInt8 {
        case identity      = 0
        case rot90         = 1
        case rot180        = 2
        case rot270        = 3
        case mirrorX       = 4
        case transpose     = 5
        case mirrorY       = 6
        case antiTranspose = 7
    }

    // ---- Chunk-Typen ----
    public enum ChunkType {
        public static let enco = "ENCO"  // Encoder-Informationen und Einstellungen
        public static let orgn = "ORGN"  // Informationen aus der Quelle
        public static let deco = "DECO"  // Decoder-Hinweise
        public static let meta = "META"  // Metadaten, nicht aus der Quelle
        public static let text = "TEXT"  // Freitext (z. B. Copyright)
        public static let post = "POST"  // Postprocessing-Informationen
        public static let misc = "MISC"  // Sonstiges
    }

    // ---- Feste Chunk-Namen: Typ: [Name: Value-Type] ----
    public static let chunkNames: [String: [String: ValueType]] = [
        "ENCO": [
            "encoder": .text,
            "credits": .text,
            "quality": .uint,
            "effort":  .uint,
        ],
        "ORGN": [
            "source_name":   .text,
            "src_size":      .uint,
            "camera_make":   .text,
            "camera_model":  .text,
            "lens":          .text,
            "date_taken":    .text,
            "exposure_time": .float,
            "f_number":      .float,
            "iso":           .uint,
            "focal_length":  .float,
            "focal_35mm":    .uint,
            "author":        .text,
            "software":      .text,
            "copyright":     .text,
            "description":   .text,
            "transfer":      .text,
            "primaries":     .text,
        ],
        "DECO": [
            "deblock":    .uint,
            "iterations": .uint,
            "epsilon":    .float,
        ],
    ]

    // ---- Decoder-Standardwerte ----
    public static let defaultDeblock    = 0
    public static let defaultIterations = 16
    public static let defaultEpsilon    = 0.5

    // ---- Thumbnail-Formate und Raw-Codec ----
    public static let thumbnailFormats = ["JPEG", "PNG ", "WEBP", "AVIF"]   // nur JPEG definiert
    public static let rawCodecNone     = "NONE"

    // ---- Feste Größen ----
    public static let chunkFixedSize    = 19  // 4+1+2+8+4 ohne Name und Daten
    public static let rawEntryFixedSize = 30  // 4+2+8+4+4+8 ohne Name, Metadaten, Daten

    // ---- Grenzwerte ----
    public enum Limits {
        public static let maxDimension: UInt32 = 1 << 20
        public static let bitsPerChannel = 8
        public static let dcBits         = 1...12
        public static let sBits          = 1...7
        public static let domainShift    = 0...4
        public static let minBlockMin    = 2
        public static let maxBlockMax    = 256
        public static let maxPixels      = 456_785_920
    }

    /* ---- Chunk-Layout (variabel, n = name_length, m = data_length) ----
     *   0        char[4] type
     *   4        u8      value_type
     *   5        u16     name_length (n)
     *   7        utf8    name
     *   7+n      u64     data_length (m)
     *   15+n     bytes   data
     *   15+n+m   u32     crc (über type bis data)
     *
     * ---- Raw-Eintrag (variabel) ----
     *   char[4] file_type, u16 name_length, utf8 file_name, u64 file_size,
     *   char[4] file_codec ("NONE" = unverändert), u32 metadata_length,
     *   utf8 metadata, u64 file_data_size, bytes data
     */
}
