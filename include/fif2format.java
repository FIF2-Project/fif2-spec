/*
 * FIF2 Format-Definition (Spec v3.3) – www.fif2.org
 * Spezifikation: https://fif2.org/fif2-spec.html
 * Alle Mehrbyte-Werte Little-Endian. Lesen z. B. mit
 *   ByteBuffer b = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN);
 *   int width = b.getInt(fif2format.Offset.WIDTH);
 * Java kennt keine vorzeichenlosen Typen: u32 mit Integer.toUnsignedLong(),
 * u16 mit Short.toUnsignedInt(), u8 mit Byte.toUnsignedInt() umwandeln.
 *
 * ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
 */

public final class fif2format {

    private fif2format() {}

    // ---- Allgemein ----
    public static final String MAGIC         = "FIF2";
    public static final int    MAGIC_U32     = 0x32464946;   // 'F','I','F','2' als u32 LE
    public static final int    VERSION_MAJOR = 3;
    public static final int    VERSION_MINOR = 3;
    public static final int    HEADER_SIZE   = 144;

    // ---- Header-Offsets ----
    public static final class Offset {
        private Offset() {}
        public static final int MAGIC            = 0x00;  // char[4]
        public static final int VERSION_MAJOR    = 0x04;  // u8
        public static final int VERSION_MINOR    = 0x05;  // u8
        public static final int COMPRESSED       = 0x06;  // u8
        public static final int ENCRYPTED        = 0x07;  // u8
        public static final int FILE_SIZE        = 0x08;  // u64
        public static final int WIDTH            = 0x10;  // u32
        public static final int HEIGHT           = 0x14;  // u32
        public static final int BITS_PER_CHANNEL = 0x18;  // u8
        public static final int COLOUR_MODEL     = 0x19;  // u8
        public static final int SUBSAMPLING      = 0x1A;  // u8
        public static final int CHROMA_MODE      = 0x1B;  // u8
        public static final int DC_BITS          = 0x1C;  // u8
        public static final int S_BITS           = 0x1D;  // u8
        public static final int DOMAIN_SHIFT     = 0x1E;  // u8
        public static final int CODING_FLAGS     = 0x1F;  // u8
        public static final int MIN_BLOCK        = 0x20;  // u16
        public static final int MAX_BLOCK        = 0x22;  // u16
        public static final int TILE_SIZE        = 0x24;  // u32
        public static final int DETAIL_OFFSET    = 0x28;  // u64
        public static final int SOURCE_WIDTH     = 0x30;  // u32
        public static final int SOURCE_HEIGHT    = 0x34;  // u32
        public static final int SOURCE_SCALE     = 0x38;  // f64
        public static final int THUMBNAIL_COUNT  = 0x40;  // u8
        public static final int COMPRESSION      = 0x41;  // u8
        public static final int ENCRYPTION       = 0x42;  // u8
        public static final int RESERVED1        = 0x43;  // u8
        public static final int REMARKS          = 0x44;  // char[4]
        public static final int CHUNK_COUNT      = 0x48;  // u32
        public static final int CHUNK_CRC        = 0x4C;  // u32
        public static final int CHUNK_SIZE       = 0x50;  // u64
        public static final int THUMBNAIL_SIZE   = 0x58;  // u64
        public static final int FIC_SIZE         = 0x60;  // u64
        public static final int RAW_SIZE         = 0x68;  // u64
        public static final int THUMBNAIL_CRC    = 0x70;  // u32
        public static final int FIC_CRC          = 0x74;  // u32
        public static final int RAW_CRC          = 0x78;  // u32
        public static final int RESERVED2        = 0x7C;  // 16 Bytes
        public static final int HEADER_CRC       = 0x8C;  // u32, über 0x00–0x8B
    }

    // ---- Thumbnail-Verzeichniseintrag (26 Bytes, entry_length kann größer sein) ----
    public static final class ThumbnailEntry {
        private ThumbnailEntry() {}
        public static final int ENTRY_LENGTH = 0;   // u16
        public static final int FORMAT       = 2;   // char[4]
        public static final int WIDTH        = 6;   // u32
        public static final int HEIGHT       = 10;  // u32
        public static final int DATA_SIZE    = 14;  // u64
        public static final int DATA_CRC     = 22;  // u32
        public static final int SIZE         = 26;
    }

    // ---- Bits in compressed (0x06) und encrypted (0x07) ----
    public static final int SECTION_CHUNKS     = 0x01;
    public static final int SECTION_THUMBNAILS = 0x02;
    public static final int SECTION_FIC        = 0x04;
    public static final int SECTION_RAW        = 0x08;

    public static final int CODING_PLANAR = 0x01;

    // ---- Enums (Zahlenwerte wie in der Datei) ----
    public static final class ColourModel {
        private ColourModel() {}
        public static final int GREY  = 0;
        public static final int YCBCR = 3;
    }

    public static final class Subsampling {
        private Subsampling() {}
        public static final int S444 = 0;
        public static final int S420 = 1;
    }

    public static final class ChromaMode {
        private ChromaMode() {}
        public static final int SHARED    = 0;
        public static final int FROM_LUMA = 1;
    }

    public static final class Compression {
        private Compression() {}
        public static final int NONE    = 0;
        public static final int DEFLATE = 1;
    }

    public static final class Encryption {
        private Encryption() {}
        public static final int NONE     = 0;
        public static final int BLOWFISH = 1;
    }

    public static final class ValueType {
        private ValueType() {}
        public static final int BINARY = 0;
        public static final int UINT   = 1;
        public static final int INT    = 2;
        public static final int FLOAT  = 3;
        public static final int TEXT   = 4;
    }

    public static final class Symmetry {
        private Symmetry() {}
        public static final int IDENTITY       = 0;
        public static final int ROT90          = 1;
        public static final int ROT180         = 2;
        public static final int ROT270         = 3;
        public static final int MIRROR_X       = 4;
        public static final int TRANSPOSE      = 5;
        public static final int MIRROR_Y       = 6;
        public static final int ANTI_TRANSPOSE = 7;
    }

    // ---- Chunk-Typen ----
    public static final String CHUNK_ENCO = "ENCO";  // Encoder-Informationen und Einstellungen
    public static final String CHUNK_ORGN = "ORGN";  // Informationen aus der Quelle
    public static final String CHUNK_DECO = "DECO";  // Decoder-Hinweise
    public static final String CHUNK_META = "META";  // Metadaten, nicht aus der Quelle
    public static final String CHUNK_TEXT = "TEXT";  // Freitext (z. B. Copyright)
    public static final String CHUNK_POST = "POST";  // Postprocessing-Informationen
    public static final String CHUNK_MISC = "MISC";  // Sonstiges

    // ---- Feste Chunk-Namen (Value-Type im Kommentar) ----
    // ENCO
    public static final String NAME_ENCODER       = "encoder";        // text
    public static final String NAME_CREDITS       = "credits";        // text
    public static final String NAME_QUALITY       = "quality";        // uint 0–100
    public static final String NAME_EFFORT        = "effort";         // uint 0–9
    // ORGN
    public static final String NAME_SOURCE_NAME   = "source_name";    // text
    public static final String NAME_SRC_SIZE      = "src_size";       // uint
    public static final String NAME_CAMERA_MAKE   = "camera_make";    // text
    public static final String NAME_CAMERA_MODEL  = "camera_model";   // text
    public static final String NAME_LENS          = "lens";           // text
    public static final String NAME_DATE_TAKEN    = "date_taken";     // text, ISO 8601
    public static final String NAME_EXPOSURE_TIME = "exposure_time";  // float
    public static final String NAME_F_NUMBER      = "f_number";       // float
    public static final String NAME_ISO           = "iso";            // uint
    public static final String NAME_FOCAL_LENGTH  = "focal_length";   // float
    public static final String NAME_FOCAL_35MM    = "focal_35mm";     // uint
    public static final String NAME_AUTHOR        = "author";         // text
    public static final String NAME_SOFTWARE      = "software";       // text
    public static final String NAME_COPYRIGHT     = "copyright";      // text
    public static final String NAME_DESCRIPTION   = "description";    // text
    public static final String NAME_TRANSFER      = "transfer";       // text
    public static final String NAME_PRIMARIES     = "primaries";      // text
    // DECO
    public static final String NAME_DEBLOCK       = "deblock";        // uint 0–100
    public static final String NAME_ITERATIONS    = "iterations";     // uint, 0 = keine
    public static final String NAME_EPSILON       = "epsilon";        // float, 0 = keine

    // ---- Decoder-Standardwerte ----
    public static final int    DEFAULT_DEBLOCK    = 0;
    public static final int    DEFAULT_ITERATIONS = 16;
    public static final double DEFAULT_EPSILON    = 0.5;

    // ---- Thumbnail-Formate und Raw-Codec ----
    public static final String THUMB_JPEG     = "JPEG";  // definiert
    public static final String THUMB_PNG      = "PNG ";  // reserviert
    public static final String THUMB_WEBP     = "WEBP";  // reserviert
    public static final String THUMB_AVIF     = "AVIF";  // reserviert
    public static final String RAW_CODEC_NONE = "NONE";

    // ---- Feste Größen ----
    public static final int CHUNK_FIXED_SIZE     = 19;  // 4+1+2+8+4 ohne Name und Daten
    public static final int RAW_ENTRY_FIXED_SIZE = 30;  // 4+2+8+4+4+8 ohne Name, Metadaten, Daten

    // ---- Grenzwerte ----
    public static final int  MAX_DIMENSION    = 1 << 20;
    public static final int  BITS_PER_CHANNEL = 8;
    public static final int  DC_BITS_MIN      = 1;
    public static final int  DC_BITS_MAX      = 12;
    public static final int  S_BITS_MIN       = 1;
    public static final int  S_BITS_MAX       = 7;
    public static final int  DOMAIN_SHIFT_MIN = 0;
    public static final int  DOMAIN_SHIFT_MAX = 4;
    public static final int  MIN_BLOCK_MIN    = 2;
    public static final int  MAX_BLOCK_MAX    = 256;
    public static final long MAX_PIXELS       = 456785920L;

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
