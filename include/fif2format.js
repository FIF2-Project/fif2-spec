/*
 * FIF2 Format-Definition (Spec v3.3) – www.fif2.org
 * Spezifikation: https://fif2.org/fif2-spec.html
 * Alle Mehrbyte-Werte Little-Endian. 'view' = DataView-Methode (mit littleEndian = true).
 * ES-Modul: import { FIF2 } from './fif2format.js';
 *
 * ©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
 */

export const FIF2 = Object.freeze({
    magic:        'FIF2',
    versionMajor: 3,
    versionMinor: 3,
    headerSize:   144,

    // Header (fest 144 Bytes): Name: [Offset, Größe, Typ, DataView-Methode]
    header: {
        magic:            [0x00, 4,  'char[4]', null],
        version_major:    [0x04, 1,  'u8',      'getUint8'],
        version_minor:    [0x05, 1,  'u8',      'getUint8'],
        compressed:       [0x06, 1,  'u8',      'getUint8'],
        encrypted:        [0x07, 1,  'u8',      'getUint8'],
        file_size:        [0x08, 8,  'u64',     'getBigUint64'],
        width:            [0x10, 4,  'u32',     'getUint32'],
        height:           [0x14, 4,  'u32',     'getUint32'],
        bits_per_channel: [0x18, 1,  'u8',      'getUint8'],
        colour_model:     [0x19, 1,  'u8',      'getUint8'],
        subsampling:      [0x1A, 1,  'u8',      'getUint8'],
        chroma_mode:      [0x1B, 1,  'u8',      'getUint8'],
        dc_bits:          [0x1C, 1,  'u8',      'getUint8'],
        s_bits:           [0x1D, 1,  'u8',      'getUint8'],
        domain_shift:     [0x1E, 1,  'u8',      'getUint8'],
        coding_flags:     [0x1F, 1,  'u8',      'getUint8'],
        min_block:        [0x20, 2,  'u16',     'getUint16'],
        max_block:        [0x22, 2,  'u16',     'getUint16'],
        tile_size:        [0x24, 4,  'u32',     'getUint32'],
        detail_offset:    [0x28, 8,  'u64',     'getBigUint64'],
        source_width:     [0x30, 4,  'u32',     'getUint32'],
        source_height:    [0x34, 4,  'u32',     'getUint32'],
        source_scale:     [0x38, 8,  'f64',     'getFloat64'],
        thumbnail_count:  [0x40, 1,  'u8',      'getUint8'],
        compression:      [0x41, 1,  'u8',      'getUint8'],
        encryption:       [0x42, 1,  'u8',      'getUint8'],
        reserved1:        [0x43, 1,  'u8',      'getUint8'],
        remarks:          [0x44, 4,  'char[4]', null],
        chunk_count:      [0x48, 4,  'u32',     'getUint32'],
        chunk_crc:        [0x4C, 4,  'u32',     'getUint32'],
        chunk_size:       [0x50, 8,  'u64',     'getBigUint64'],
        thumbnail_size:   [0x58, 8,  'u64',     'getBigUint64'],
        fic_size:         [0x60, 8,  'u64',     'getBigUint64'],
        raw_size:         [0x68, 8,  'u64',     'getBigUint64'],
        thumbnail_crc:    [0x70, 4,  'u32',     'getUint32'],
        fic_crc:          [0x74, 4,  'u32',     'getUint32'],
        raw_crc:          [0x78, 4,  'u32',     'getUint32'],
        reserved2:        [0x7C, 16, 'bytes',   null],
        header_crc:       [0x8C, 4,  'u32',     'getUint32'],
    },

    // Bits in 'compressed' (0x06) und 'encrypted' (0x07)
    sectionBits: {
        chunks:     0x01,
        thumbnails: 0x02,
        fic:        0x04,
        raw:        0x08,
    },

    codingFlags: {
        planar: 0x01,
    },

    colourModel: { GREY: 0, YCBCR: 3 },
    subsampling: { S444: 0, S420: 1 },
    chromaMode:  { SHARED: 0, FROM_LUMA: 1 },
    compression: { NONE: 0, DEFLATE: 1 },
    encryption:  { NONE: 0, BLOWFISH: 1 },

    valueType: {
        BINARY: 0,
        UINT:   1,
        INT:    2,
        FLOAT:  3,
        TEXT:   4,
    },

    chunkType: {
        ENCO: 'Encoder-Informationen und Einstellungen',
        ORGN: 'Informationen aus der Quelle',
        DECO: 'Decoder-Hinweise',
        META: 'Metadaten, nicht aus der Quelle',
        TEXT: 'Freitext (z. B. Copyright)',
        POST: 'Postprocessing-Informationen',
        MISC: 'Sonstiges',
    },

    // Feste Chunk-Namen: Typ: {Name: Value-Type}
    chunkNames: {
        ENCO: {
            encoder: 'text',
            credits: 'text',
            quality: 'uint',
            effort:  'uint',
        },
        ORGN: {
            source_name:   'text',
            src_size:      'uint',
            camera_make:   'text',
            camera_model:  'text',
            lens:          'text',
            date_taken:    'text',
            exposure_time: 'float',
            f_number:      'float',
            iso:           'uint',
            focal_length:  'float',
            focal_35mm:    'uint',
            author:        'text',
            software:      'text',
            copyright:     'text',
            description:   'text',
            transfer:      'text',
            primaries:     'text',
        },
        DECO: {
            deblock:    'uint',
            iterations: 'uint',
            epsilon:    'float',
        },
    },

    decoderDefaults: {
        deblock:    0,
        iterations: 16,
        epsilon:    0.5,
    },

    symmetry: {
        IDENTITY:       0,
        ROT90:          1,
        ROT180:         2,
        ROT270:         3,
        MIRROR_X:       4,
        TRANSPOSE:      5,
        MIRROR_Y:       6,
        ANTI_TRANSPOSE: 7,
    },

    thumbnailFormat: ['JPEG', 'PNG ', 'WEBP', 'AVIF'],   // nur JPEG definiert
    rawCodec:        ['NONE'],

    // Thumbnail-Verzeichniseintrag (26 Bytes): Name: [Offset, Größe, Typ, DataView-Methode]
    thumbnailEntry: {
        entry_length: [0,  2, 'u16',     'getUint16'],
        format:       [2,  4, 'char[4]', null],
        width:        [6,  4, 'u32',     'getUint32'],
        height:       [10, 4, 'u32',     'getUint32'],
        data_size:    [14, 8, 'u64',     'getBigUint64'],
        data_crc:     [22, 4, 'u32',     'getUint32'],
    },

    // Chunk (variable Länge): Reihenfolge der Felder
    chunkLayout: {
        type:        ['char[4]', null],
        value_type:  ['u8',      'getUint8'],
        name_length: ['u16',     'getUint16'],
        name:        ['utf8',    null],          // name_length Bytes
        data_length: ['u64',     'getBigUint64'],
        data:        ['bytes',   null],          // data_length Bytes
        crc:         ['u32',     'getUint32'],   // über type bis data
    },

    // Raw-Eintrag (variable Länge): Reihenfolge der Felder
    rawEntryLayout: {
        file_type:       ['char[4]', null],
        name_length:     ['u16',     'getUint16'],
        file_name:       ['utf8',    null],
        file_size:       ['u64',     'getBigUint64'],
        file_codec:      ['char[4]', null],
        metadata_length: ['u32',     'getUint32'],
        metadata:        ['utf8',    null],
        file_data_size:  ['u64',     'getBigUint64'],
        data:            ['bytes',   null],
    },

    limits: {
        maxDimension:   1 << 20,
        bitsPerChannel: 8,
        dcBits:         [1, 12],
        sBits:          [1, 7],
        domainShift:    [0, 4],
        minBlockMin:    2,
        maxBlockMax:    256,
        maxPixels:      456785920,
    },
});
