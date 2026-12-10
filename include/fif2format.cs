/*
 * FIF2 Format-Definition (Spec v3.3) – www.fif2.org
 * Spezifikation: https://fif2.org/fif2-spec.html
 * Alle Mehrbyte-Werte Little-Endian. Die Structs gelten direkt nur auf
 * Little-Endian-Systemen (x86, x64, ARM LE).
 * Lesen z. B. mit: var h = MemoryMarshal.Read<Fif2Header>(bytes);
 *
 * ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
 */

using System.Runtime.InteropServices;

namespace Fif2Format
{
    public static class Fif2
    {
        // ---- Allgemein ----
        public const string Magic        = "FIF2";
        public const uint   MagicU32     = 0x32464946;   // 'F','I','F','2' als u32 LE
        public const byte   VersionMajor = 3;
        public const byte   VersionMinor = 3;
        public const int    HeaderSize   = 144;

        // ---- Bits in Compressed (0x06) und Encrypted (0x07) ----
        public const byte SectionChunks     = 0x01;
        public const byte SectionThumbnails = 0x02;
        public const byte SectionFic        = 0x04;
        public const byte SectionRaw        = 0x08;

        public const byte CodingPlanar = 0x01;

        // ---- Chunk-Typen ----
        public const string ChunkEnco = "ENCO";   // Encoder-Informationen und Einstellungen
        public const string ChunkOrgn = "ORGN";   // Informationen aus der Quelle
        public const string ChunkDeco = "DECO";   // Decoder-Hinweise
        public const string ChunkMeta = "META";   // Metadaten, nicht aus der Quelle
        public const string ChunkText = "TEXT";   // Freitext (z. B. Copyright)
        public const string ChunkPost = "POST";   // Postprocessing-Informationen
        public const string ChunkMisc = "MISC";   // Sonstiges

        // ---- Feste Chunk-Namen (Value-Type im Kommentar) ----
        // ENCO
        public const string NameEncoder      = "encoder";        // text
        public const string NameCredits      = "credits";        // text
        public const string NameQuality      = "quality";        // uint 0–100
        public const string NameEffort       = "effort";         // uint 0–9
        // ORGN
        public const string NameSourceName   = "source_name";    // text
        public const string NameSrcSize      = "src_size";       // uint
        public const string NameCameraMake   = "camera_make";    // text
        public const string NameCameraModel  = "camera_model";   // text
        public const string NameLens         = "lens";           // text
        public const string NameDateTaken    = "date_taken";     // text, ISO 8601
        public const string NameExposureTime = "exposure_time";  // float
        public const string NameFNumber      = "f_number";       // float
        public const string NameIso          = "iso";            // uint
        public const string NameFocalLength  = "focal_length";   // float
        public const string NameFocal35mm    = "focal_35mm";     // uint
        public const string NameAuthor       = "author";         // text
        public const string NameSoftware     = "software";       // text
        public const string NameCopyright    = "copyright";      // text
        public const string NameDescription  = "description";    // text
        public const string NameTransfer     = "transfer";       // text
        public const string NamePrimaries    = "primaries";      // text
        // DECO
        public const string NameDeblock      = "deblock";        // uint 0–100
        public const string NameIterations   = "iterations";     // uint, 0 = keine
        public const string NameEpsilon      = "epsilon";        // float, 0 = keine

        // ---- Decoder-Standardwerte ----
        public const int    DefaultDeblock    = 0;
        public const int    DefaultIterations = 16;
        public const double DefaultEpsilon    = 0.5;

        // ---- Thumbnail-Formate und Raw-Codec ----
        public const string ThumbJpeg    = "JPEG";   // definiert
        public const string ThumbPng     = "PNG ";   // reserviert
        public const string ThumbWebp    = "WEBP";   // reserviert
        public const string ThumbAvif    = "AVIF";   // reserviert
        public const string RawCodecNone = "NONE";

        // ---- Feste Größen ----
        public const int ThumbnailEntrySize = 26;
        public const int ChunkFixedSize     = 19;   // 4+1+2+8+4 ohne Name und Daten
        public const int RawEntryFixedSize  = 30;   // 4+2+8+4+4+8 ohne Name, Metadaten, Daten

        // ---- Grenzwerte ----
        public const uint MaxDimension   = 1u << 20;
        public const int  BitsPerChannel = 8;
        public const int  DcBitsMin      = 1;
        public const int  DcBitsMax      = 12;
        public const int  SBitsMin       = 1;
        public const int  SBitsMax       = 7;
        public const int  DomainShiftMin = 0;
        public const int  DomainShiftMax = 4;
        public const int  MinBlockMin    = 2;
        public const int  MaxBlockMax    = 256;
        public const long MaxPixels      = 456785920;

        /* ---- Chunk-Layout (variabel, n = NameLength, m = DataLength) ----
         *   0        char[4] Type
         *   4        u8      ValueType
         *   5        u16     NameLength (n)
         *   7        utf8    Name
         *   7+n      u64     DataLength (m)
         *   15+n     bytes   Data
         *   15+n+m   u32     CRC (über Type bis Data)
         *
         * ---- Raw-Eintrag (variabel) ----
         *   char[4] FileType, u16 NameLength, utf8 FileName, u64 FileSize,
         *   char[4] FileCodec ("NONE" = unverändert), u32 MetadataLength,
         *   utf8 Metadata, u64 FileDataSize, bytes Data
         */
    }

    // ---- Header-Offsets ----
    public static class Fif2Offset
    {
        public const int Magic          = 0x00;  // char[4]
        public const int VersionMajor   = 0x04;  // u8
        public const int VersionMinor   = 0x05;  // u8
        public const int Compressed     = 0x06;  // u8
        public const int Encrypted      = 0x07;  // u8
        public const int FileSize       = 0x08;  // u64
        public const int Width          = 0x10;  // u32
        public const int Height         = 0x14;  // u32
        public const int BitsPerChannel = 0x18;  // u8
        public const int ColourModel    = 0x19;  // u8
        public const int Subsampling    = 0x1A;  // u8
        public const int ChromaMode     = 0x1B;  // u8
        public const int DcBits         = 0x1C;  // u8
        public const int SBits          = 0x1D;  // u8
        public const int DomainShift    = 0x1E;  // u8
        public const int CodingFlags    = 0x1F;  // u8
        public const int MinBlock       = 0x20;  // u16
        public const int MaxBlock       = 0x22;  // u16
        public const int TileSize       = 0x24;  // u32
        public const int DetailOffset   = 0x28;  // u64
        public const int SourceWidth    = 0x30;  // u32
        public const int SourceHeight   = 0x34;  // u32
        public const int SourceScale    = 0x38;  // f64
        public const int ThumbnailCount = 0x40;  // u8
        public const int Compression    = 0x41;  // u8
        public const int Encryption     = 0x42;  // u8
        public const int Reserved1      = 0x43;  // u8
        public const int Remarks        = 0x44;  // char[4]
        public const int ChunkCount     = 0x48;  // u32
        public const int ChunkCrc       = 0x4C;  // u32
        public const int ChunkSize      = 0x50;  // u64
        public const int ThumbnailSize  = 0x58;  // u64
        public const int FicSize        = 0x60;  // u64
        public const int RawSize        = 0x68;  // u64
        public const int ThumbnailCrc   = 0x70;  // u32
        public const int FicCrc         = 0x74;  // u32
        public const int RawCrc         = 0x78;  // u32
        public const int Reserved2      = 0x7C;  // 16 Bytes
        public const int HeaderCrc      = 0x8C;  // u32, über 0x00–0x8B
    }

    // ---- Enums ----
    public enum Fif2ColourModel : byte { Grey = 0, YCbCr = 3 }
    public enum Fif2Subsampling : byte { S444 = 0, S420 = 1 }
    public enum Fif2ChromaMode  : byte { Shared = 0, FromLuma = 1 }
    public enum Fif2Compression : byte { None = 0, Deflate = 1 }
    public enum Fif2Encryption  : byte { None = 0, Blowfish = 1 }

    public enum Fif2ValueType : byte
    {
        Binary = 0,
        UInt   = 1,
        Int    = 2,
        Float  = 3,
        Text   = 4
    }

    public enum Fif2Symmetry : byte
    {
        Identity      = 0,
        Rot90         = 1,
        Rot180        = 2,
        Rot270        = 3,
        MirrorX       = 4,
        Transpose     = 5,
        MirrorY       = 6,
        AntiTranspose = 7
    }

    // ---- Header (144 Bytes) ----
    // Magic und Remarks als u32 (4 ASCII-Zeichen), Reserved2 als 2 × u64.
    [StructLayout(LayoutKind.Explicit, Size = 144, Pack = 1)]
    public struct Fif2Header
    {
        [FieldOffset(0x00)] public uint   Magic;
        [FieldOffset(0x04)] public byte   VersionMajor;
        [FieldOffset(0x05)] public byte   VersionMinor;
        [FieldOffset(0x06)] public byte   Compressed;
        [FieldOffset(0x07)] public byte   Encrypted;
        [FieldOffset(0x08)] public ulong  FileSize;
        [FieldOffset(0x10)] public uint   Width;
        [FieldOffset(0x14)] public uint   Height;
        [FieldOffset(0x18)] public byte   BitsPerChannel;
        [FieldOffset(0x19)] public byte   ColourModel;
        [FieldOffset(0x1A)] public byte   Subsampling;
        [FieldOffset(0x1B)] public byte   ChromaMode;
        [FieldOffset(0x1C)] public byte   DcBits;
        [FieldOffset(0x1D)] public byte   SBits;
        [FieldOffset(0x1E)] public byte   DomainShift;
        [FieldOffset(0x1F)] public byte   CodingFlags;
        [FieldOffset(0x20)] public ushort MinBlock;
        [FieldOffset(0x22)] public ushort MaxBlock;
        [FieldOffset(0x24)] public uint   TileSize;
        [FieldOffset(0x28)] public ulong  DetailOffset;
        [FieldOffset(0x30)] public uint   SourceWidth;
        [FieldOffset(0x34)] public uint   SourceHeight;
        [FieldOffset(0x38)] public double SourceScale;
        [FieldOffset(0x40)] public byte   ThumbnailCount;
        [FieldOffset(0x41)] public byte   Compression;
        [FieldOffset(0x42)] public byte   Encryption;
        [FieldOffset(0x43)] public byte   Reserved1;
        [FieldOffset(0x44)] public uint   Remarks;
        [FieldOffset(0x48)] public uint   ChunkCount;
        [FieldOffset(0x4C)] public uint   ChunkCrc;
        [FieldOffset(0x50)] public ulong  ChunkSize;
        [FieldOffset(0x58)] public ulong  ThumbnailSize;
        [FieldOffset(0x60)] public ulong  FicSize;
        [FieldOffset(0x68)] public ulong  RawSize;
        [FieldOffset(0x70)] public uint   ThumbnailCrc;
        [FieldOffset(0x74)] public uint   FicCrc;
        [FieldOffset(0x78)] public uint   RawCrc;
        [FieldOffset(0x7C)] public ulong  Reserved2a;
        [FieldOffset(0x84)] public ulong  Reserved2b;
        [FieldOffset(0x8C)] public uint   HeaderCrc;
    }

    // ---- Thumbnail-Verzeichniseintrag (26 Bytes, EntryLength kann größer sein) ----
    [StructLayout(LayoutKind.Explicit, Size = 26, Pack = 1)]
    public struct Fif2ThumbnailEntry
    {
        [FieldOffset(0)]  public ushort EntryLength;
        [FieldOffset(2)]  public uint   Format;     // 4 ASCII-Zeichen
        [FieldOffset(6)]  public uint   Width;
        [FieldOffset(10)] public uint   Height;
        [FieldOffset(14)] public ulong  DataSize;
        [FieldOffset(22)] public uint   DataCrc;
    }
}
