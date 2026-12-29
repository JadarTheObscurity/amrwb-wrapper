from __future__ import annotations

import ctypes
import sys
from pathlib import Path

import numpy as np


LIBRARY = Path(__file__).resolve().parent / (
    "libamrwb.dylib" if sys.platform == "darwin" else "libamrwb.so")

RATE = 16000
FRAME = 320             # samples in one AMR-WB frame (20 ms)
FRAMES_PER_PACKET = 4   # 80 ms per packet
SPEECH_BITS = (132, 177, 253, 285, 317, 365, 397, 461, 477)  # modes 0..8


def load_library() -> ctypes.CDLL:
    lib = ctypes.CDLL(str(LIBRARY))
    pcm = np.ctypeslib.ndpointer(np.int16, flags="C_CONTIGUOUS")
    lib.E_IF_init.restype = lib.D_IF_init.restype = ctypes.c_void_p
    lib.E_IF_encode.argtypes = [ctypes.c_void_p, ctypes.c_short, pcm,
                                ctypes.c_char_p, ctypes.c_short]
    lib.D_IF_decode.argtypes = [ctypes.c_void_p, ctypes.c_char_p, pcm, ctypes.c_int]
    lib.D_IF_decode.restype = None
    return lib


class AmrwbEncoder:
    """Keeps the codec state from one frame to the next."""

    def __init__(self, mode: int) -> None:
        self.lib = load_library()
        self.state = self.lib.E_IF_init()
        self.mode = mode

    def encode(self, pcm: np.ndarray) -> bytes:
        """20 ms of PCM -> one frame: a header byte followed by the speech bytes."""
        out = ctypes.create_string_buffer(61)
        # copy(): the codec modifies its input buffer
        size = self.lib.E_IF_encode(self.state, self.mode, pcm.copy(), out, 0)
        return out.raw[:size]


class AmrwbDecoder:
    def __init__(self) -> None:
        self.lib = load_library()
        self.state = self.lib.D_IF_init()

    def decode(self, frame: bytes) -> np.ndarray:
        pcm = np.zeros(FRAME, np.int16)
        self.lib.D_IF_decode(self.state, ctypes.create_string_buffer(frame, len(frame)), pcm, 0)
        return pcm
