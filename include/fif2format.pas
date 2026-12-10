{
  FIF2 Format-Definition (Spec v3.3) – www.fif2.org
  Spezifikation: https://fif2.org/fif2-spec.html
  Alle Mehrbyte-Werte Little-Endian. Die Records gelten direkt nur auf
  Little-Endian-Systemen (x86, x64, ARM LE). Delphi und Free Pascal.

  ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
}

unit FIF2Format;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

const
  { ---- Allgemein ---- }
  FIF2_MAGIC                = 'FIF2';
  FIF2_MAGIC_U32            = $32464946;   { 'F','I','F','2' als u32 LE }
  FIF2_VERSION_MAJOR        = 3;
  FIF2_VERSION_MINOR        = 3;
  FIF2_HEADER_SIZE          = 144;

  { ---- Header-Offsets ---- }
  FIF2_OFS_MAGIC            = $00;  { char[4] }
  FIF2_OFS_VERSION_MAJOR    = $04;  { u8  }
  FIF2_OFS_VERSION_MINOR    = $05;  { u8  }
  FIF2_OFS_COMPRESSED       = $06;  { u8  }
  FIF2_OFS_ENCRYPTED        = $07;  { u8  }
  FIF2_OFS_FILE_SIZE        = $08;  { u64 }
  FIF2_OFS_WIDTH            = $10;  { u32 }
  FIF2_OFS_HEIGHT           = $14;  { u32 }
  FIF2_OFS_BITS_PER_CHANNEL = $18;  { u8  }
  FIF2_OFS_COLOUR_MODEL     = $19;  { u8  }
  FIF2_OFS_SUBSAMPLING      = $1A;  { u8  }
  FIF2_OFS_CHROMA_MODE      = $1B;  { u8  }
  FIF2_OFS_DC_BITS          = $1C;  { u8  }
  FIF2_OFS_S_BITS           = $1D;  { u8  }
  FIF2_OFS_DOMAIN_SHIFT     = $1E;  { u8  }
  FIF2_OFS_CODING_FLAGS     = $1F;  { u8  }
  FIF2_OFS_MIN_BLOCK        = $20;  { u16 }
  FIF2_OFS_MAX_BLOCK        = $22;  { u16 }
  FIF2_OFS_TILE_SIZE        = $24;  { u32 }
  FIF2_OFS_DETAIL_OFFSET    = $28;  { u64 }
  FIF2_OFS_SOURCE_WIDTH     = $30;  { u32 }
  FIF2_OFS_SOURCE_HEIGHT    = $34;  { u32 }
  FIF2_OFS_SOURCE_SCALE     = $38;  { f64 }
  FIF2_OFS_THUMBNAIL_COUNT  = $40;  { u8  }
  FIF2_OFS_COMPRESSION      = $41;  { u8  }
  FIF2_OFS_ENCRYPTION       = $42;  { u8  }
  FIF2_OFS_RESERVED1        = $43;  { u8  }
  FIF2_OFS_REMARKS          = $44;  { char[4] }
  FIF2_OFS_CHUNK_COUNT      = $48;  { u32 }
  FIF2_OFS_CHUNK_CRC        = $4C;  { u32 }
  FIF2_OFS_CHUNK_SIZE       = $50;  { u64 }
  FIF2_OFS_THUMBNAIL_SIZE   = $58;  { u64 }
  FIF2_OFS_FIC_SIZE         = $60;  { u64 }
  FIF2_OFS_RAW_SIZE         = $68;  { u64 }
  FIF2_OFS_THUMBNAIL_CRC    = $70;  { u32 }
  FIF2_OFS_FIC_CRC          = $74;  { u32 }
  FIF2_OFS_RAW_CRC          = $78;  { u32 }
  FIF2_OFS_RESERVED2        = $7C;  { 16 Bytes }
  FIF2_OFS_HEADER_CRC       = $8C;  { u32, über $00–$8B }

  { ---- Bits in Compressed ($06) und Encrypted ($07) ---- }
  FIF2_SECTION_CHUNKS       = $01;
  FIF2_SECTION_THUMBNAILS   = $02;
  FIF2_SECTION_FIC          = $04;
  FIF2_SECTION_RAW          = $08;

  FIF2_CODING_PLANAR        = $01;

  { ---- Farbmodell ---- }
  FIF2_COLOUR_GREY          = 0;
  FIF2_COLOUR_YCBCR         = 3;

  { ---- Subsampling ---- }
  FIF2_SUBSAMPLING_444      = 0;
  FIF2_SUBSAMPLING_420      = 1;

  { ---- Chroma-Modus ---- }
  FIF2_CHROMA_SHARED        = 0;
  FIF2_CHROMA_FROM_LUMA     = 1;

  { ---- Kompression / Verschlüsselung ---- }
  FIF2_COMPRESSION_NONE     = 0;
  FIF2_COMPRESSION_DEFLATE  = 1;
  FIF2_ENCRYPTION_NONE      = 0;
  FIF2_ENCRYPTION_BLOWFISH  = 1;

  { ---- Value-Types ---- }
  FIF2_VALUE_BINARY         = 0;
  FIF2_VALUE_UINT           = 1;
  FIF2_VALUE_INT            = 2;
  FIF2_VALUE_FLOAT          = 3;
  FIF2_VALUE_TEXT           = 4;

  { ---- Symmetrien ---- }
  FIF2_SYM_IDENTITY         = 0;
  FIF2_SYM_ROT90            = 1;
  FIF2_SYM_ROT180           = 2;
  FIF2_SYM_ROT270           = 3;
  FIF2_SYM_MIRROR_X         = 4;
  FIF2_SYM_TRANSPOSE        = 5;
  FIF2_SYM_MIRROR_Y         = 6;
  FIF2_SYM_ANTI_TRANSPOSE   = 7;

  { ---- Chunk-Typen ---- }
  FIF2_CHUNK_ENCO           = 'ENCO';  { Encoder-Informationen und Einstellungen }
  FIF2_CHUNK_ORGN           = 'ORGN';  { Informationen aus der Quelle }
  FIF2_CHUNK_DECO           = 'DECO';  { Decoder-Hinweise }
  FIF2_CHUNK_META           = 'META';  { Metadaten, nicht aus der Quelle }
  FIF2_CHUNK_TEXT           = 'TEXT';  { Freitext (z. B. Copyright) }
  FIF2_CHUNK_POST           = 'POST';  { Postprocessing-Informationen }
  FIF2_CHUNK_MISC           = 'MISC';  { Sonstiges }

  { ---- Feste Chunk-Namen (Value-Type im Kommentar) ---- }
  { ENCO }
  FIF2_NAME_ENCODER         = 'encoder';        { text }
  FIF2_NAME_CREDITS         = 'credits';        { text }
  FIF2_NAME_QUALITY         = 'quality';        { uint 0–100 }
  FIF2_NAME_EFFORT          = 'effort';         { uint 0–9 }
  { ORGN }
  FIF2_NAME_SOURCE_NAME     = 'source_name';    { text }
  FIF2_NAME_SRC_SIZE        = 'src_size';       { uint }
  FIF2_NAME_CAMERA_MAKE     = 'camera_make';    { text }
  FIF2_NAME_CAMERA_MODEL    = 'camera_model';   { text }
  FIF2_NAME_LENS            = 'lens';           { text }
  FIF2_NAME_DATE_TAKEN      = 'date_taken';     { text, ISO 8601 }
  FIF2_NAME_EXPOSURE_TIME   = 'exposure_time';  { float }
  FIF2_NAME_F_NUMBER        = 'f_number';       { float }
  FIF2_NAME_ISO             = 'iso';            { uint }
  FIF2_NAME_FOCAL_LENGTH    = 'focal_length';   { float }
  FIF2_NAME_FOCAL_35MM      = 'focal_35mm';     { uint }
  FIF2_NAME_AUTHOR          = 'author';         { text }
  FIF2_NAME_SOFTWARE        = 'software';       { text }
  FIF2_NAME_COPYRIGHT       = 'copyright';      { text }
  FIF2_NAME_DESCRIPTION     = 'description';    { text }
  FIF2_NAME_TRANSFER        = 'transfer';       { text }
  FIF2_NAME_PRIMARIES       = 'primaries';      { text }
  { DECO }
  FIF2_NAME_DEBLOCK         = 'deblock';        { uint 0–100 }
  FIF2_NAME_ITERATIONS      = 'iterations';     { uint, 0 = keine }
  FIF2_NAME_EPSILON         = 'epsilon';        { float, 0 = keine }

  { ---- Decoder-Standardwerte ---- }
  FIF2_DEFAULT_DEBLOCK      = 0;
  FIF2_DEFAULT_ITERATIONS   = 16;
  FIF2_DEFAULT_EPSILON      = 0.5;

  { ---- Thumbnail-Formate und Raw-Codec ---- }
  FIF2_THUMB_JPEG           = 'JPEG';  { definiert }
  FIF2_THUMB_PNG            = 'PNG ';  { reserviert }
  FIF2_THUMB_WEBP           = 'WEBP';  { reserviert }
  FIF2_THUMB_AVIF           = 'AVIF';  { reserviert }
  FIF2_RAW_CODEC_NONE       = 'NONE';

  { ---- Feste Größen ---- }
  FIF2_THUMBNAIL_ENTRY_SIZE = 26;
  FIF2_CHUNK_FIXED_SIZE     = 19;  { 4+1+2+8+4 ohne Name und Daten }
  FIF2_RAW_ENTRY_FIXED_SIZE = 30;  { 4+2+8+4+4+8 ohne Name, Metadaten, Daten }

  { ---- Grenzwerte ---- }
  FIF2_MAX_DIMENSION        = 1 shl 20;
  FIF2_BITS_PER_CHANNEL     = 8;
  FIF2_DC_BITS_MIN          = 1;
  FIF2_DC_BITS_MAX          = 12;
  FIF2_S_BITS_MIN           = 1;
  FIF2_S_BITS_MAX           = 7;
  FIF2_DOMAIN_SHIFT_MIN     = 0;
  FIF2_DOMAIN_SHIFT_MAX     = 4;
  FIF2_MIN_BLOCK_MIN        = 2;
  FIF2_MAX_BLOCK_MAX        = 256;
  FIF2_MAX_PIXELS           = 456785920;

type
  TFIF2Tag = array[0..3] of AnsiChar;

  { Header (144 Bytes) }
  TFIF2Header = packed record
    Magic          : TFIF2Tag;
    VersionMajor   : Byte;
    VersionMinor   : Byte;
    Compressed     : Byte;
    Encrypted      : Byte;
    FileSize       : UInt64;
    Width          : Cardinal;
    Height         : Cardinal;
    BitsPerChannel : Byte;
    ColourModel    : Byte;
    Subsampling    : Byte;
    ChromaMode     : Byte;
    DcBits         : Byte;
    SBits          : Byte;
    DomainShift    : Byte;
    CodingFlags    : Byte;
    MinBlock       : Word;
    MaxBlock       : Word;
    TileSize       : Cardinal;
    DetailOffset   : UInt64;
    SourceWidth    : Cardinal;
    SourceHeight   : Cardinal;
    SourceScale    : Double;
    ThumbnailCount : Byte;
    Compression    : Byte;
    Encryption     : Byte;
    Reserved1      : Byte;
    Remarks        : TFIF2Tag;
    ChunkCount     : Cardinal;
    ChunkCrc       : Cardinal;
    ChunkSize      : UInt64;
    ThumbnailSize  : UInt64;
    FicSize        : UInt64;
    RawSize        : UInt64;
    ThumbnailCrc   : Cardinal;
    FicCrc         : Cardinal;
    RawCrc         : Cardinal;
    Reserved2      : array[0..15] of Byte;
    HeaderCrc      : Cardinal;
  end;

  { Thumbnail-Verzeichniseintrag (26 Bytes, EntryLength kann größer sein) }
  TFIF2ThumbnailEntry = packed record
    EntryLength : Word;
    Format      : TFIF2Tag;
    Width       : Cardinal;
    Height      : Cardinal;
    DataSize    : UInt64;
    DataCrc     : Cardinal;
  end;

  { Chunk-Layout (variabel, n = NameLength, m = DataLength):
      0        char[4] Type
      4        u8      ValueType
      5        u16     NameLength (n)
      7        utf8    Name
      7+n      u64     DataLength (m)
      15+n     bytes   Data
      15+n+m   u32     CRC (über Type bis Data) }

  { Raw-Eintrag (variabel):
      char[4] FileType, u16 NameLength, utf8 FileName, u64 FileSize,
      char[4] FileCodec ('NONE' = unverändert), u32 MetadataLength,
      utf8 Metadata, u64 FileDataSize, bytes Data }

implementation

{$IF SizeOf(TFIF2Header) <> FIF2_HEADER_SIZE}
  {$MESSAGE FATAL 'TFIF2Header muss 144 Bytes sein'}
{$IFEND}
{$IF SizeOf(TFIF2ThumbnailEntry) <> FIF2_THUMBNAIL_ENTRY_SIZE}
  {$MESSAGE FATAL 'TFIF2ThumbnailEntry muss 26 Bytes sein'}
{$IFEND}

end.
