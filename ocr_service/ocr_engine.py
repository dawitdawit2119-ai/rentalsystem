"""
Pluggable OCR Engine wrapper supporting Surya OCR, Tesseract (amh+eng),
and an OpenCV-only fallback diagnostic mode when no OCR binary is installed.
"""

from __future__ import annotations

import os
import shutil
from typing import Optional, Tuple

import numpy as np
from PIL import Image


def detect_available_engine() -> str:
    """Selects the best installed OCR engine unless OCR_ENGINE env var overrides it."""
    preferred = os.getenv("OCR_ENGINE", "auto").lower().strip()
    if preferred in {"surya", "tesseract", "opencv-only"}:
        return preferred

    try:
        import surya  # noqa: F401
        return "surya"
    except ImportError:
        pass

    if shutil.which("tesseract") is not None:
        try:
            import pytesseract  # noqa: F401
            return "tesseract"
        except ImportError:
            pass

    return "opencv-only"


def run_ocr_on_image(img: np.ndarray, engine: Optional[str] = None) -> Tuple[str, float, str]:
    """
    Runs OCR on a preprocessed OpenCV image.
    Returns (extracted_text, confidence_0_to_1, engine_used).
    """
    chosen = engine or detect_available_engine()
    pil_img = Image.fromarray(img) if len(img.shape) == 2 else Image.fromarray(img[:, :, ::-1])

    if chosen == "tesseract":
        import pytesseract

        langs = os.getenv("TESSERACT_LANGS", "amh+eng")
        try:
            data = pytesseract.image_to_data(
                pil_img, lang=langs, config="--psm 6", output_type=pytesseract.Output.DICT
            )
            words = [w.strip() for w in data.get("text", []) if w and w.strip()]
            confs = [float(c) for c in data.get("conf", []) if str(c).lstrip("-").isdigit() and float(c) >= 0]
            avg_conf = (sum(confs) / len(confs) / 100.0) if confs else 0.0
            text = pytesseract.image_to_string(pil_img, lang=langs, config="--psm 6")
            return text.strip(), round(avg_conf, 4), f"tesseract:{langs}"
        except pytesseract.TesseractError:
            # Fallback to eng only if amh traineddata is missing
            text = pytesseract.image_to_string(pil_img, lang="eng", config="--psm 6")
            return text.strip(), 0.70, "tesseract:eng"

    if chosen == "surya":
        from surya.recognition import RecognitionPredictor
        from surya.detection import DetectionPredictor

        det_predictor = DetectionPredictor()
        rec_predictor = RecognitionPredictor()
        preds = rec_predictor([pil_img], det_predictor=det_predictor)
        lines = []
        confs = []
        if preds:
            for line in preds[0].text_lines:
                lines.append(line.text)
                if getattr(line, "confidence", None) is not None:
                    confs.append(float(line.confidence))
        avg_conf = (sum(confs) / len(confs)) if confs else 0.85
        return "\n".join(lines).strip(), round(avg_conf, 4), "surya"

    # OpenCV-only mode (no external OCR binary installed locally)
    return "", 0.0, "opencv-only"
