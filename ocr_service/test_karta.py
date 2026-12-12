"""
CLI test script to run the OpenCV Karta check (and OCR if installed) on any image file.

Usage:
    python ocr_service/test_karta.py path/to/karta.jpg --debug-dir ./ocr_debug
"""

from __future__ import annotations

import argparse
import json
import os
import sys

import cv2

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from karta_pipeline import parse_karta_fields, preprocess_karta, save_debug_artifacts
from ocr_engine import detect_available_engine, run_ocr_on_image


def main() -> int:
    parser = argparse.ArgumentParser(description="Test OpenCV + OCR Karta pipeline on a local image.")
    parser.add_argument("image_path", help="Path to Karta image (.jpg/.png)")
    parser.add_argument("--subcity", default="Bishoftu", help="Expected subcity/city")
    parser.add_argument("--woreda", default="03", help="Expected woreda")
    parser.add_argument("--debug-dir", default="", help="Optional directory to save cleaned OpenCV images")
    args = parser.parse_args()

    img = cv2.imread(args.image_path)
    if img is None:
        print(f"Error: could not read image at {args.image_path}", file=sys.stderr)
        return 1

    preprocessed = preprocess_karta(img)
    engine = detect_available_engine()

    full_text, full_conf, engine_used = run_ocr_on_image(preprocessed.ocr_ready, engine=engine)
    roi_texts = {}
    if engine_used != "opencv-only":
        for name, roi_mat in preprocessed.rois.items():
            txt, _, _ = run_ocr_on_image(roi_mat, engine=engine)
            roi_texts[name] = txt

    fields = parse_karta_fields(
        full_text=full_text,
        roi_texts=roi_texts,
        default_subcity=args.subcity,
        default_woreda=args.woreda,
    )

    saved = save_debug_artifacts(preprocessed, args.debug_dir) if args.debug_dir else {}

    report = {
        "engineUsed": engine_used,
        "quality": {
            "width": preprocessed.quality.width,
            "height": preprocessed.quality.height,
            "blurScore": preprocessed.quality.blur_score,
            "isBlurry": preprocessed.quality.is_blurry,
            "meanBrightness": preprocessed.quality.mean_brightness,
            "passed": preprocessed.quality.passed,
            "warnings": preprocessed.quality.warnings,
        },
        "qrData": preprocessed.qr_data,
        "ocrConfidence": full_conf,
        "extractedFields": fields,
        "debugArtifacts": saved,
        "rawTextPreview": full_text[:1000] if full_text else "(No OCR binary installed locally; OpenCV preprocessing & QR check completed)",
    }

    print(json.dumps(report, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
