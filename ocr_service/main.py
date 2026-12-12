"""
FastAPI Microservice for Ethiopian Karta (Title Deed) OpenCV Preprocessing & OCR.
"""

from __future__ import annotations

from typing import Dict, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from karta_pipeline import (
    decode_base64_image,
    encode_image_png_base64,
    parse_karta_fields,
    preprocess_karta,
    save_debug_artifacts,
)
from ocr_engine import detect_available_engine, run_ocr_on_image

app = FastAPI(
    title="Ethiopian Karta OpenCV & OCR Service",
    version="1.0.0",
    description="Sovereign on-premise OpenCV preprocessing, stamp removal, QR decoding, and OCR extraction for Karta title deeds.",
)


class ExtractKartaRequest(BaseModel):
    deedImageBase64: str
    subCity: str = ""
    woreda: str = ""
    saveDebugDir: Optional[str] = None
    includeDebugImages: bool = False


@app.get("/health")
def health():
    return {
        "status": "ok",
        "ocrEngine": detect_available_engine(),
    }


@app.post("/extract-karta")
def extract_karta(req: ExtractKartaRequest):
    try:
        img = decode_base64_image(req.deedImageBase64)
    except Exception as exc:
        raise HTTPException(status_code=400, detail=f"Invalid base64 image: {exc}") from exc

    preprocessed = preprocess_karta(img)
    engine = detect_available_engine()

    full_text, full_conf, engine_used = run_ocr_on_image(preprocessed.ocr_ready, engine=engine)

    roi_texts: Dict[str, str] = {}
    roi_confs = []
    if engine_used != "opencv-only":
        for name, roi_mat in preprocessed.rois.items():
            txt, conf, _ = run_ocr_on_image(roi_mat, engine=engine)
            roi_texts[name] = txt
            if conf > 0:
                roi_confs.append(conf)

    fields = parse_karta_fields(
        full_text=full_text,
        roi_texts=roi_texts,
        default_subcity=req.subCity,
        default_woreda=req.woreda,
    )

    debug_paths: Dict[str, str] = {}
    if req.saveDebugDir:
        debug_paths = save_debug_artifacts(preprocessed, req.saveDebugDir)

    debug_images: Dict[str, str] = {}
    if req.includeDebugImages:
        debug_images = {
            "stampRemovedPngBase64": encode_image_png_base64(preprocessed.stamp_removed),
            "ocrReadyPngBase64": encode_image_png_base64(preprocessed.ocr_ready),
        }

    overall_conf = round(sum(roi_confs) / len(roi_confs), 4) if roi_confs else full_conf

    return {
        "engineUsed": engine_used,
        "quality": {
            "width": preprocessed.quality.width,
            "height": preprocessed.quality.height,
            "blurScore": preprocessed.quality.blur_score,
            "isBlurry": preprocessed.quality.is_blurry,
            "meanBrightness": preprocessed.quality.mean_brightness,
            "isTooDark": preprocessed.quality.is_too_dark,
            "passed": preprocessed.quality.passed,
            "warnings": preprocessed.quality.warnings,
        },
        "qrData": preprocessed.qr_data,
        "confidence": overall_conf,
        "extractedFields": fields,
        "rawText": full_text,
        "roiTexts": roi_texts,
        "debugPaths": debug_paths,
        "debugImages": debug_images,
    }
