/*
 * FIF2 Format-Definition (Spec v3.3) – www.fif2.org
 * Spezifikation: https://fif2.org/fif2-spec.html
 * Alle Mehrbyte-Werte Little-Endian. Die Structs gelten direkt nur auf
 * Little-Endian-Systemen (x86, x64, ARM LE).
 *
 * ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
 */

#ifndef FIF2FORMAT_H
#define FIF2FORMAT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* ---- Allgemein ---------------------------------------------------------- */

#define FIF2_MAGIC                "FIF2"
#define FIF2_MAGIC_U32            0x32464946u   /* 'F','I','F','2' als u32 LE */
#define FIF2_VERSION_MAJOR        3
#define FIF2_VERSION_MINOR        3
#define FIF2_HEADER_SIZE          144

/* ---- Header-Offsets ----------------------------------------------------- */

#define FIF2_OFS_MAGIC            0x00  /* char[4] */
#define FIF2_OFS_VERSION_MAJOR    0x04  /* u8  */
#define FIF2_OFS_VERSION_MINOR    0x05  /* u8  */
#define FIF2_OFS_COMPRESSED       0x06  /* u8  */
#define FIF2_OFS_ENCRYPTED        0x07  /* u8  */
#define FIF2_OFS_FILE_SIZE        0x08  /* u64 */
#define FIF2_OFS_WIDTH            0x10  /* u32 */
#define FIF2_OFS_HEIGHT           0x14  /* u32 */
#define FIF2_OFS_BITS_PER_CHANNEL 0x18  /* u8  */
#define FIF2_OFS_COLOUR_MODEL     0x19  /* u8  */
#define FIF2_OFS_SUBSAMPLING      0x1A  /* u8  */
#define FIF2_OFS_CHROMA_MODE      0x1B  /* u8  */
#define FIF2_OFS_DC_BITS          0x1C  /* u8  */
#define FIF2_OFS_S_BITS           0x1D  /* u8  */
#define FIF2_OFS_DOMAIN_SHIFT     0x1E  /* u8  */
#define FIF2_OFS_CODING_FLAGS     0x1F  /* u8  */
#define FIF2_OFS_MIN_BLOCK        0x20  /* u16 */
#define FIF2_OFS_MAX_BLOCK        0x22  /* u16 */
#define FIF2_OFS_TILE_SIZE        0x24  /* u32 */
#define FIF2_OFS_DETAIL_OFFSET    0x28  /* u64 */
#define FIF2_OFS_SOURCE_WIDTH     0x30  /* u32 */
#define FIF2_OFS_SOURCE_HEIGHT    0x34  /* u32 */
#define FIF2_OFS_SOURCE_SCALE     0x38  /* f64 */
#define FIF2_OFS_THUMBNAIL_COUNT  0x40  /* u8  */
#define FIF2_OFS_COMPRESSION      0x41  /* u8  */
#define FIF2_OFS_ENCRYPTION       0x42  /* u8  */
#define FIF2_OFS_RESERVED1        0x43  /* u8  */
#define FIF2_OFS_REMARKS          0x44  /* char[4] */
#define FIF2_OFS_CHUNK_COUNT      0x48  /* u32 */
#define FIF2_OFS_CHUNK_CRC        0x4C  /* u32 */
#define FIF2_OFS_CHUNK_SIZE       0x50  /* u64 */
#define FIF2_OFS_THUMBNAIL_SIZE   0x58  /* u64 */
#define FIF2_OFS_FIC_SIZE         0x60  /* u64 */
#define FIF2_OFS_RAW_SIZE         0x68  /* u64 */
#define FIF2_OFS_THUMBNAIL_CRC    0x70  /* u32 */
#define FIF2_OFS_FIC_CRC          0x74  /* u32 */
#define FIF2_OFS_RAW_CRC          0x78  /* u32 */
#define FIF2_OFS_RESERVED2        0x7C  /* 16 Bytes */
#define FIF2_OFS_HEADER_CRC       0x8C  /* u32, über 0x00–0x8B */

/* ---- Header-Struct (144 Bytes) ----------------------------------------- */

#pragma pack(push, 1)

typedef struct fif2_header {
    char     magic[4];
    uint8_t  version_major;
    uint8_t  version_minor;
    uint8_t  compressed;
    uint8_t  encrypted;
    uint64_t file_size;
    uint32_t width;
    uint32_t height;
    uint8_t  bits_per_channel;
    uint8_t  colour_model;
    uint8_t  subsampling;
    uint8_t  chroma_mode;
    uint8_t  dc_bits;
    uint8_t  s_bits;
    uint8_t  domain_shift;
    uint8_t  coding_flags;
    uint16_t min_block;
    uint16_t max_block;
    uint32_t tile_size;
    uint64_t detail_offset;
    uint32_t source_width;
    uint32_t source_height;
    double   source_scale;
    uint8_t  thumbnail_count;
    uint8_t  compression;
    uint8_t  encryption;
    uint8_t  reserved1;
    char     remarks[4];
    uint32_t chunk_count;
    uint32_t chunk_crc;
    uint64_t chunk_size;
    uint64_t thumbnail_size;
    uint64_t fic_size;
    uint64_t raw_size;
    uint32_t thumbnail_crc;
    uint32_t fic_crc;
    uint32_t raw_crc;
    uint8_t  reserved2[16];
    uint32_t header_crc;
} fif2_header;

/* Thumbnail-Verzeichniseintrag (26 Bytes, entry_length kann größer sein) */
typedef struct fif2_thumbnail_entry {
    uint16_t entry_length;
    char     format[4];
    uint32_t width;
    uint32_t height;
    uint64_t data_size;
    uint32_t data_crc;
} fif2_thumbnail_entry;

#pragma pack(pop)

#define FIF2_THUMBNAIL_ENTRY_SIZE 26

#if defined(__cplusplus) && __cplusplus >= 201103L
static_assert(sizeof(fif2_header) == FIF2_HEADER_SIZE, "fif2_header muss 144 Bytes sein");
static_assert(sizeof(fif2_thumbnail_entry) == FIF2_THUMBNAIL_ENTRY_SIZE, "fif2_thumbnail_entry muss 26 Bytes sein");
#elif defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L
_Static_assert(sizeof(fif2_header) == FIF2_HEADER_SIZE, "fif2_header muss 144 Bytes sein");
_Static_assert(sizeof(fif2_thumbnail_entry) == FIF2_THUMBNAIL_ENTRY_SIZE, "fif2_thumbnail_entry muss 26 Bytes sein");
#endif

/* ---- Bits in compressed (0x06) und encrypted (0x07) -------------------- */

#define FIF2_SECTION_CHUNKS       0x01
#define FIF2_SECTION_THUMBNAILS   0x02
#define FIF2_SECTION_FIC          0x04
#define FIF2_SECTION_RAW          0x08

#define FIF2_CODING_PLANAR        0x01

/* ---- Enums -------------------------------------------------------------- */

enum fif2_colour_model {
    FIF2_COLOUR_GREY  = 0,
    FIF2_COLOUR_YCBCR = 3
};

enum fif2_subsampling {
    FIF2_SUBSAMPLING_444 = 0,
    FIF2_SUBSAMPLING_420 = 1
};

enum fif2_chroma_mode {
    FIF2_CHROMA_SHARED    = 0,
    FIF2_CHROMA_FROM_LUMA = 1
};

enum fif2_compression {
    FIF2_COMPRESSION_NONE    = 0,
    FIF2_COMPRESSION_DEFLATE = 1
};

enum fif2_encryption {
    FIF2_ENCRYPTION_NONE     = 0,
    FIF2_ENCRYPTION_BLOWFISH = 1
};

enum fif2_value_type {
    FIF2_VALUE_BINARY = 0,
    FIF2_VALUE_UINT   = 1,
    FIF2_VALUE_INT    = 2,
    FIF2_VALUE_FLOAT  = 3,
    FIF2_VALUE_TEXT   = 4
};

enum fif2_symmetry {
    FIF2_SYM_IDENTITY       = 0,
    FIF2_SYM_ROT90          = 1,
    FIF2_SYM_ROT180         = 2,
    FIF2_SYM_ROT270         = 3,
    FIF2_SYM_MIRROR_X       = 4,
    FIF2_SYM_TRANSPOSE      = 5,
    FIF2_SYM_MIRROR_Y       = 6,
    FIF2_SYM_ANTI_TRANSPOSE = 7
};

/* ---- Chunk-Typen -------------------------------------------------------- */

#define FIF2_CHUNK_ENCO "ENCO"  /* Encoder-Informationen und Einstellungen */
#define FIF2_CHUNK_ORGN "ORGN"  /* Informationen aus der Quelle */
#define FIF2_CHUNK_DECO "DECO"  /* Decoder-Hinweise */
#define FIF2_CHUNK_META "META"  /* Metadaten, nicht aus der Quelle */
#define FIF2_CHUNK_TEXT "TEXT"  /* Freitext (z. B. Copyright) */
#define FIF2_CHUNK_POST "POST"  /* Postprocessing-Informationen */
#define FIF2_CHUNK_MISC "MISC"  /* Sonstiges */

/* ---- Feste Chunk-Namen (Value-Type im Kommentar) ----------------------- */

/* ENCO */
#define FIF2_NAME_ENCODER       "encoder"        /* text */
#define FIF2_NAME_CREDITS       "credits"        /* text */
#define FIF2_NAME_QUALITY       "quality"        /* uint 0–100 */
#define FIF2_NAME_EFFORT        "effort"         /* uint 0–9 */
/* ORGN */
#define FIF2_NAME_SOURCE_NAME   "source_name"    /* text */
#define FIF2_NAME_SRC_SIZE      "src_size"       /* uint */
#define FIF2_NAME_CAMERA_MAKE   "camera_make"    /* text */
#define FIF2_NAME_CAMERA_MODEL  "camera_model"   /* text */
#define FIF2_NAME_LENS          "lens"           /* text */
#define FIF2_NAME_DATE_TAKEN    "date_taken"     /* text, ISO 8601 */
#define FIF2_NAME_EXPOSURE_TIME "exposure_time"  /* float */
#define FIF2_NAME_F_NUMBER      "f_number"       /* float */
#define FIF2_NAME_ISO           "iso"            /* uint */
#define FIF2_NAME_FOCAL_LENGTH  "focal_length"   /* float */
#define FIF2_NAME_FOCAL_35MM    "focal_35mm"     /* uint */
#define FIF2_NAME_AUTHOR        "author"         /* text */
#define FIF2_NAME_SOFTWARE      "software"       /* text */
#define FIF2_NAME_COPYRIGHT     "copyright"      /* text */
#define FIF2_NAME_DESCRIPTION   "description"    /* text */
#define FIF2_NAME_TRANSFER      "transfer"       /* text */
#define FIF2_NAME_PRIMARIES     "primaries"      /* text */
/* DECO */
#define FIF2_NAME_DEBLOCK       "deblock"        /* uint 0–100 */
#define FIF2_NAME_ITERATIONS    "iterations"     /* uint, 0 = keine */
#define FIF2_NAME_EPSILON       "epsilon"        /* float, 0 = keine */

/* ---- Decoder-Standardwerte --------------------------------------------- */

#define FIF2_DEFAULT_DEBLOCK      0
#define FIF2_DEFAULT_ITERATIONS   16
#define FIF2_DEFAULT_EPSILON      0.5

/* ---- Thumbnail-Formate und Raw-Codec ----------------------------------- */

#define FIF2_THUMB_JPEG "JPEG"   /* definiert */
#define FIF2_THUMB_PNG  "PNG "   /* reserviert */
#define FIF2_THUMB_WEBP "WEBP"   /* reserviert */
#define FIF2_THUMB_AVIF "AVIF"   /* reserviert */

#define FIF2_RAW_CODEC_NONE "NONE"

/* ---- Chunk-Layout (variabel, n = name_length, m = data_length) ---------
 *   0        char[4] type
 *   4        u8      value_type
 *   5        u16     name_length (n)
 *   7        utf8    name
 *   7+n      u64     data_length (m)
 *   15+n     bytes   data
 *   15+n+m   u32     crc (über type bis data)
 */
#define FIF2_CHUNK_FIXED_SIZE   19   /* 4+1+2+8+4 ohne name und data */

/* ---- Raw-Eintrag (variabel) ---------------------------------------------
 *   char[4] file_type
 *   u16     name_length (n)
 *   utf8    file_name
 *   u64     file_size
 *   char[4] file_codec ("NONE" = unverändert)
 *   u32     metadata_length (k)
 *   utf8    metadata
 *   u64     file_data_size (d)
 *   bytes   data
 */
#define FIF2_RAW_ENTRY_FIXED_SIZE 30  /* 4+2+8+4+4+8 ohne Name, Metadaten, Daten */

/* ---- Grenzwerte --------------------------------------------------------- */

#define FIF2_MAX_DIMENSION      (1u << 20)
#define FIF2_BITS_PER_CHANNEL   8
#define FIF2_DC_BITS_MIN        1
#define FIF2_DC_BITS_MAX        12
#define FIF2_S_BITS_MIN         1
#define FIF2_S_BITS_MAX         7
#define FIF2_DOMAIN_SHIFT_MIN   0
#define FIF2_DOMAIN_SHIFT_MAX   4
#define FIF2_MIN_BLOCK_MIN      2
#define FIF2_MAX_BLOCK_MAX      256
#define FIF2_MAX_PIXELS         456785920u

#ifdef __cplusplus
}
#endif

#endif /* FIF2FORMAT_H */
