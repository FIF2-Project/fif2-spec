"""
FIF2 Format-Definition (Spec v3.3) – www.fif2.org
Spezifikation: https://fif2.org/fif2-spec.html
Alle Mehrbyte-Werte Little-Endian. 'struct' = Formatcode für struct.unpack_from('<' + code, ...).

©2026 by Rezar Behzad | www.RezarBehzad.com | Germany
"""

FIF2 = {
    'magic':         b'FIF2',
    'version_major': 3,
    'version_minor': 3,
    'header_size':   144,

    # Header (fest 144 Bytes): Name: (Offset, Größe, Typ, struct-Code)
    'header': {
        'magic':            (0x00, 4,  'char[4]', '4s'),
        'version_major':    (0x04, 1,  'u8',      'B'),
        'version_minor':    (0x05, 1,  'u8',      'B'),
        'compressed':       (0x06, 1,  'u8',      'B'),
        'encrypted':        (0x07, 1,  'u8',      'B'),
        'file_size':        (0x08, 8,  'u64',     'Q'),
        'width':            (0x10, 4,  'u32',     'I'),
        'height':           (0x14, 4,  'u32',     'I'),
        'bits_per_channel': (0x18, 1,  'u8',      'B'),
        'colour_model':     (0x19, 1,  'u8',      'B'),
        'subsampling':      (0x1A, 1,  'u8',      'B'),
        'chroma_mode':      (0x1B, 1,  'u8',      'B'),
        'dc_bits':          (0x1C, 1,  'u8',      'B'),
        's_bits':           (0x1D, 1,  'u8',      'B'),
        'domain_shift':     (0x1E, 1,  'u8',      'B'),
        'coding_flags':     (0x1F, 1,  'u8',      'B'),
        'min_block':        (0x20, 2,  'u16',     'H'),
        'max_block':        (0x22, 2,  'u16',     'H'),
        'tile_size':        (0x24, 4,  'u32',     'I'),
        'detail_offset':    (0x28, 8,  'u64',     'Q'),
        'source_width':     (0x30, 4,  'u32',     'I'),
        'source_height':    (0x34, 4,  'u32',     'I'),
        'source_scale':     (0x38, 8,  'f64',     'd'),
        'thumbnail_count':  (0x40, 1,  'u8',      'B'),
        'compression':      (0x41, 1,  'u8',      'B'),
        'encryption':       (0x42, 1,  'u8',      'B'),
        'reserved1':        (0x43, 1,  'u8',      'B'),
        'remarks':          (0x44, 4,  'char[4]', '4s'),
        'chunk_count':      (0x48, 4,  'u32',     'I'),
        'chunk_crc':        (0x4C, 4,  'u32',     'I'),
        'chunk_size':       (0x50, 8,  'u64',     'Q'),
        'thumbnail_size':   (0x58, 8,  'u64',     'Q'),
        'fic_size':         (0x60, 8,  'u64',     'Q'),
        'raw_size':         (0x68, 8,  'u64',     'Q'),
        'thumbnail_crc':    (0x70, 4,  'u32',     'I'),
        'fic_crc':          (0x74, 4,  'u32',     'I'),
        'raw_crc':          (0x78, 4,  'u32',     'I'),
        'reserved2':        (0x7C, 16, 'bytes',   '16s'),
        'header_crc':       (0x8C, 4,  'u32',     'I'),
    },

    # Bits in 'compressed' (0x06) und 'encrypted' (0x07)
    'section_bits': {
        'chunks':     0x01,
        'thumbnails': 0x02,
        'fic':        0x04,
        'raw':        0x08,
    },

    'coding_flags': {
        'planar': 0x01,
    },

    'colour_model': {
        0: 'grey',
        3: 'ycbcr',
    },

    'subsampling': {
        0: '4:4:4',
        1: '4:2:0',
    },

    'chroma_mode': {
        0: 'shared',
        1: 'from_luma',
    },

    'compression': {
        0: 'none',
        1: 'deflate',
    },

    'encryption': {
        0: 'none',
        1: 'blowfish',
    },

    'value_type': {
        0: 'binary',
        1: 'uint',
        2: 'int',
        3: 'float',
        4: 'text',
    },

    'chunk_type': {
        'ENCO': 'Encoder-Informationen und Einstellungen',
        'ORGN': 'Informationen aus der Quelle',
        'DECO': 'Decoder-Hinweise',
        'META': 'Metadaten, nicht aus der Quelle',
        'TEXT': 'Freitext (z. B. Copyright)',
        'POST': 'Postprocessing-Informationen',
        'MISC': 'Sonstiges',
    },

    # Feste Chunk-Namen: Typ: {Name: Value-Type}
    'chunk_names': {
        'ENCO': {
            'encoder': 'text',
            'credits': 'text',
            'quality': 'uint',
            'effort':  'uint',
        },
        'ORGN': {
            'source_name':   'text',
            'src_size':      'uint',
            'camera_make':   'text',
            'camera_model':  'text',
            'lens':          'text',
            'date_taken':    'text',
            'exposure_time': 'float',
            'f_number':      'float',
            'iso':           'uint',
            'focal_length':  'float',
            'focal_35mm':    'uint',
            'author':        'text',
            'software':      'text',
            'copyright':     'text',
            'description':   'text',
            'transfer':      'text',
            'primaries':     'text',
        },
        'DECO': {
            'deblock':    'uint',
            'iterations': 'uint',
            'epsilon':    'float',
        },
    },

    'decoder_defaults': {
        'deblock':    0,
        'iterations': 16,
        'epsilon':    0.5,
    },

    'symmetry': {
        0: 'identity',
        1: 'rot90',
        2: 'rot180',
        3: 'rot270',
        4: 'mirror_x',
        5: 'transpose',
        6: 'mirror_y',
        7: 'anti_transpose',
    },

    'thumbnail_format': [b'JPEG', b'PNG ', b'WEBP', b'AVIF'],   # nur JPEG definiert
    'raw_codec':        [b'NONE'],

    # Thumbnail-Verzeichniseintrag (26 Bytes): Name: (Offset, Größe, Typ, struct-Code)
    'thumbnail_entry': {
        'entry_length': (0,  2, 'u16',     'H'),
        'format':       (2,  4, 'char[4]', '4s'),
        'width':        (6,  4, 'u32',     'I'),
        'height':       (10, 4, 'u32',     'I'),
        'data_size':    (14, 8, 'u64',     'Q'),
        'data_crc':     (22, 4, 'u32',     'I'),
    },

    # Chunk (variable Länge): Reihenfolge der Felder
    'chunk_layout': {
        'type':        ('char[4]', '4s'),
        'value_type':  ('u8',      'B'),
        'name_length': ('u16',     'H'),
        'name':        ('utf8',    None),   # name_length Bytes
        'data_length': ('u64',     'Q'),
        'data':        ('bytes',   None),   # data_length Bytes
        'crc':         ('u32',     'I'),    # über type bis data
    },

    # Raw-Eintrag (variable Länge): Reihenfolge der Felder
    'raw_entry_layout': {
        'file_type':       ('char[4]', '4s'),
        'name_length':     ('u16',     'H'),
        'file_name':       ('utf8',    None),
        'file_size':       ('u64',     'Q'),
        'file_codec':      ('char[4]', '4s'),
        'metadata_length': ('u32',     'I'),
        'metadata':        ('utf8',    None),
        'file_data_size':  ('u64',     'Q'),
        'data':            ('bytes',   None),
    },

    'limits': {
        'max_dimension':    1 << 20,
        'bits_per_channel': 8,
        'dc_bits':          (1, 12),
        's_bits':           (1, 7),
        'domain_shift':     (0, 4),
        'min_block_min':    2,
        'max_block_max':    256,
        'max_pixels':       456785920,
    },
}
