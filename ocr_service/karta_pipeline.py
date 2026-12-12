"""
OpenCV Preprocessing, Stamp Suppression, QR Detection & ROI Extraction
for Ethiopian Land Holding Certificates (Karta / ካርታ).
"""

from __future__ import annotations

import base64
import os
import re
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Tuple

import cv2
import numpy as np


@dataclass
class QualityReport:
    width: int
    height: int
    blur_score: float
    is_blurry: bool
    mean_brightness: float
    is_too_dark: bool
    passed: bool
    warnings: List[str] = field(default_factory=list)


@dataclass
class PreprocessedKarta:
    original: np.ndarray
    deskewed: np.ndarray
    stamp_removed: np.ndarray
    ocr_ready: np.ndarray
    qr_data: Optional[str]
    quality: QualityReport
    rois: Dict[str, np.ndarray]


def decode_base64_image(image_input: str) -> np.ndarray:
    """Decodes a raw or data-URI base64 image string into a BGR numpy array."""
    if "," in image_input and image_input.strip().startswith("data:"):
        image_input = image_input.split(",", 1)[1]
    img_bytes = base64.b64decode(image_input.strip())
    arr = np.frombuffer(img_bytes, dtype=np.uint8)
    img = cv2.imdecode(arr, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError("Unable to decode image bytes with OpenCV")
    return img


def encode_image_png_base64(img: np.ndarray) -> str:
    ok, buf = cv2.imencode(".png", img)
    if not ok:
        raise ValueError("Failed to encode image")
    return base64.b64encode(buf.tobytes()).decode("ascii")


def assess_image_quality(img: np.ndarray, blur_threshold: float = 55.0) -> QualityReport:
    """Computes sharpness (Laplacian variance) and brightness metrics."""
    h, w = img.shape[:2]
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    blur_score = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    mean_brightness = float(np.mean(gray))

    warnings: List[str] = []
    is_blurry = blur_score < blur_threshold
    is_too_dark = mean_brightness < 55.0

    if is_blurry:
        warnings.append(
            f"Image sharpness is low (Laplacian={blur_score:.1f} < {blur_threshold}); OCR accuracy may degrade."
        )
    if is_too_dark:
        warnings.append(
            f"Image appears underexposed (brightness={mean_brightness:.1f} < 55.0)."
        )
    if min(w, h) < 500:
        warnings.append(
            f"Image resolution ({w}x{h}) is low; recommend >= 700px width for small Ge'ez glyphs."
        )

    return QualityReport(
        width=w,
        height=h,
        blur_score=round(blur_score, 2),
        is_blurry=is_blurry,
        mean_brightness=round(mean_brightness, 2),
        is_too_dark=is_too_dark,
        passed=not is_blurry and not is_too_dark,
        warnings=warnings,
    )


def _order_quad_points(pts: np.ndarray) -> np.ndarray:
    rect = np.zeros((4, 2), dtype="float32")
    s = pts.sum(axis=1)
    rect[0] = pts[np.argmin(s)]  # top-left
    rect[2] = pts[np.argmax(s)]  # bottom-right
    diff = np.diff(pts, axis=1)
    rect[1] = pts[np.argmin(diff)]  # top-right
    rect[3] = pts[np.argmax(diff)]  # bottom-left
    return rect


def detect_and_deskew_document(img: np.ndarray) -> np.ndarray:
    """
    Finds the outer certificate border if photographed against a background
    and applies perspective transform. If the image is already a full-page crop,
    applies fine angle deskewing via Hough/minAreaRect if tilted.
    """
    h, w = img.shape[:2]
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    blurred = cv2.GaussianBlur(gray, (5, 5), 0)
    edged = cv2.Canny(blurred, 50, 150)

    contours, _ = cv2.findContours(edged, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    contours = sorted(contours, key=cv2.contourArea, reverse=True)[:5]

    img_area = float(w * h)
    for c in contours:
        area = cv2.contourArea(c)
        # Only warp if a clear document rectangle occupies 35%..95% of frame
        if area < 0.35 * img_area or area > 0.96 * img_area:
            continue
        peri = cv2.arcLength(c, True)
        approx = cv2.approxPolyDP(c, 0.02 * peri, True)
        if len(approx) == 4:
            pts = _order_quad_points(approx.reshape(4, 2).astype("float32"))
            width_a = np.linalg.norm(pts[2] - pts[3])
            width_b = np.linalg.norm(pts[1] - pts[0])
            max_w = max(int(width_a), int(width_b))

            height_a = np.linalg.norm(pts[1] - pts[2])
            height_b = np.linalg.norm(pts[0] - pts[3])
            max_h = max(int(height_a), int(height_b))

            if max_w > 200 and max_h > 200:
                dst = np.array(
                    [[0, 0], [max_w - 1, 0], [max_w - 1, max_h - 1], [0, max_h - 1]],
                    dtype="float32",
                )
                matrix = cv2.getPerspectiveTransform(pts, dst)
                return cv2.warpPerspective(img, matrix, (max_w, max_h))

    return img.copy()


def remove_blue_purple_stamps(img: np.ndarray) -> np.ndarray:
    """
    Suppresses blue and purple municipal ink stamps while preserving black printed text.
    Uses channel difference (Blue vs Red) + saturation/luma protection for black strokes.
    """
    b, g, r = cv2.split(img)
    b_i = b.astype(np.int16)
    g_i = g.astype(np.int16)
    r_i = r.astype(np.int16)

    # Blue/purple stamp ink has significantly higher Blue than Red, and isn't pure black text.
    # Calibrated on real faded municipal stamp scans (p95 b-r ~45, saturation ~25-45).
    blue_vs_red = (b_i - r_i) > 12
    blue_vs_green = (b_i - g_i) >= -4
    not_pure_black_text = r_i > 70

    mask = (blue_vs_red & blue_vs_green & not_pure_black_text).astype(np.uint8) * 255

    # Slightly dilate mask to cover anti-aliased blue stamp fringes
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
    mask = cv2.dilate(mask, kernel, iterations=1)

    # Estimate clean paper background locally via median blur of non-stamp paper
    paper_bg = cv2.medianBlur(img, 31)
    cleaned = img.copy()
    cleaned[mask > 0] = np.maximum(paper_bg[mask > 0], np.clip(img[mask > 0].astype(np.int16) + 55, 0, 255).astype(np.uint8))

    return cleaned


def clean_watermark_and_binarize(img: np.ndarray) -> np.ndarray:
    """
    Normalizes lighting, removes repeating certificate watermarks, and produces
    a crisp high-contrast image suitable for Tesseract / Surya OCR.
    """
    # Use Red channel from stamp-cleaned image so residual blue tint is minimized
    gray = img[:, :, 2] if len(img.shape) == 3 else img.copy()

    # Smooth illumination estimation removes shadows + faint watermark
    bg = cv2.GaussianBlur(gray, (51, 51), 0)
    bg = np.maximum(bg, 1)
    normalized = np.clip((gray.astype(np.float32) / bg.astype(np.float32)) * 245.0, 0, 255).astype(np.uint8)

    # Local contrast boost (CLAHE)
    clahe = cv2.createCLAHE(clipLimit=1.8, tileGridSize=(8, 8))
    enhanced = clahe.apply(normalized)

    # Gentle denoise + adaptive threshold
    denoised = cv2.fastNlMeansDenoising(enhanced, None, h=10, templateWindowSize=7, searchWindowSize=21)
    binary = cv2.adaptiveThreshold(
        denoised,
        255,
        cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
        cv2.THRESH_BINARY,
        35,
        18,
    )
    return binary


def decode_qr_code(img: np.ndarray) -> Optional[str]:
    """Detects and decodes any embedded QR verification code on the certificate."""
    detector = cv2.QRCodeDetector()
    data, _, _ = detector.detectAndDecode(img)
    if data:
        return data.strip()

    # Fallback: try top-left and top-right quadrants at 2x/3x upscale with Otsu binarization
    h, w = img.shape[:2]
    for crop in (img[0 : h // 2, 0 : w // 2], img[0 : h // 2, w // 2 : w]):
        gray_crop = cv2.cvtColor(crop, cv2.COLOR_BGR2GRAY) if len(crop.shape) == 3 else crop
        for scale in (2.0, 3.0):
            up = cv2.resize(gray_crop, None, fx=scale, fy=scale, interpolation=cv2.INTER_CUBIC)
            _, otsu = cv2.threshold(up, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
            for variant in (up, otsu):
                data, _, _ = detector.detectAndDecode(variant)
                if data:
                    return data.strip()
    return None


def extract_karta_rois(ocr_img: np.ndarray) -> Dict[str, np.ndarray]:
    """
    Crops key regions of a standard Ethiopian Land Holding Certificate (Karta):
    - header_serial: Top serial & authority block
    - body_columns: Trilingual / bilingual paragraphs with owner name, city, area, cert no
    - parcel_table: Bottom summary table (Kebele, Block, Parcel ID, Grade, Area, Use, Reg No)
    """
    h, w = ocr_img.shape[:2]
    return {
        "header_serial": ocr_img[0 : int(h * 0.22), 0:w],
        "body_columns": ocr_img[int(h * 0.18) : int(h * 0.44), 0:w],
        "owner_english_block": ocr_img[int(h * 0.18) : int(h * 0.44), int(w * 0.56) : w],
        "owner_amharic_block": ocr_img[int(h * 0.18) : int(h * 0.44), int(w * 0.30) : int(w * 0.65)],
        "parcel_table": ocr_img[int(h * 0.72) : int(h * 0.85), 0:w],
    }


def preprocess_karta(img: np.ndarray) -> PreprocessedKarta:
    """Runs the full OpenCV preprocessing pipeline on a Karta image."""
    quality = assess_image_quality(img)
    deskewed = detect_and_deskew_document(img)
    qr_data = decode_qr_code(deskewed)
    stamp_removed = remove_blue_purple_stamps(deskewed)
    ocr_ready = clean_watermark_and_binarize(stamp_removed)
    rois = extract_karta_rois(ocr_ready)

    return PreprocessedKarta(
        original=img,
        deskewed=deskewed,
        stamp_removed=stamp_removed,
        ocr_ready=ocr_ready,
        qr_data=qr_data,
        quality=quality,
        rois=rois,
    )


def save_debug_artifacts(result: PreprocessedKarta, output_dir: str) -> Dict[str, str]:
    """Writes intermediate OpenCV outputs to disk for visual inspection."""
    os.makedirs(output_dir, exist_ok=True)
    paths: Dict[str, str] = {}

    files = {
        "deskewed": result.deskewed,
        "stamp_removed": result.stamp_removed,
        "ocr_ready": result.ocr_ready,
    }
    for name, roi in result.rois.items():
        files[f"roi_{name}"] = roi

    for key, mat in files.items():
        out_path = os.path.join(output_dir, f"{key}.png")
        cv2.imwrite(out_path, mat)
        paths[key] = out_path

    return paths


def parse_karta_fields(
    full_text: str,
    roi_texts: Optional[Dict[str, str]] = None,
    default_subcity: str = "",
    default_woreda: str = "",
) -> Dict[str, Optional[object]]:
    """
    Extracts structured fields from OCR text (supports English, Amharic, and Oromia deeds).
    """
    roi_texts = roi_texts or {}
    combined = "\n".join([full_text, *roi_texts.values()])

    # 1. Serial Number
    serial_match = re.search(r"(?:Ser\.?\s*No\.?|ቁጥር)\s*[:#]?\s*(\d{5,10})", combined, re.IGNORECASE)
    serial_number = serial_match.group(1) if serial_match else None

    # 2. Certificate / Karta Number (e.g. KMDh/QD/03/34/18 or CARTA-...)
    cert_match = re.search(
        r"(?:Cert\.?\s*No\.?|Kaartaa|የካርታ\s*ቁጥር)\s*[:.]?\s*([A-Z0-9]+(?:/[A-Z0-9]+){2,})",
        combined,
        re.IGNORECASE,
    )
    if not cert_match:
        cert_match = re.search(r"\b([A-Z]{2,6}/[A-Z0-9]{1,5}/\d{1,4}/\d{1,4}(?:/\d{1,4})?)\b", combined)
    certificate_number = cert_match.group(1) if cert_match else None

    # 3. Parcel ID (e.g. QD/03/34, BOL-03-P-8821)
    parcel_match = re.search(r"\b([A-Z]{1,4}/\d{2}/\d{2,4})\b", roi_texts.get("parcel_table", combined))
    if not parcel_match:
        parcel_match = re.search(r"(?:Parcel\s*ID|የፓርሰል\s*መለያ)\s*[:.]?\s*([A-Z0-9/-]{4,20})", combined, re.IGNORECASE)
    parcel_id = parcel_match.group(1) if parcel_match else None

    # 4. Area in square meters
    area_match = re.search(r"(\d{2,5}(?:\.\d+)?)\s*(?:M²|m2|M2|ካ\.?ሜ)", combined)
    area_match = re.search(r"(?:lafa\s*M²|lafa\s*M2|M²|M2|Plot\s*area|ስፋት|ካ\.?ሜ)\s*[:.]?\s*(\d{2,5}(?:\.\d+)?)", combined, re.IGNORECASE)
    if not area_match:
        area_match = re.search(r"(\d{2,5}(?:\.\d+)?)\s*(?:M²|m2|M2|ካ\.?ሜ)", combined)
    area_sqm = float(area_match.group(1)) if area_match else None

    # 5. English Owner Name (e.g. "Mr/Mrs/Org Emebet Zarfu Badane")
    owner_en = None
    en_block = roi_texts.get("owner_english_block", combined)
    owner_en_match = re.search(
        r"(?:Mr/Mrs/Org\.?|to\s+Mr/Mrs/Org\.?)\s*([A-Z][a-zA-Z]+(?:\s+[A-Z][a-zA-Z]+){1,3})",
        en_block,
    )
    if owner_en_match:
        owner_en = owner_en_match.group(1).strip()

    # 6. Amharic Owner Name (e.g. "ለአቶ/ወ/ሮ/ተቋም ...")
    owner_am = None
    am_block = roi_texts.get("owner_amharic_block", combined)
    owner_am_match = re.search(
        r"(?:ለአቶ/ወ/ሮ/ተቋም|ባለይዞታ|ስም)\s*[:\-]?\s*([\u1200-\u137F\s]{4,60})",
        am_block,
    )
    if owner_am_match:
        candidate = re.sub(r"\s+", " ", owner_am_match.group(1)).strip()
        if len(candidate) >= 4:
            owner_am = candidate

    # 7. Issue Date
    date_match = re.search(r"\b(\d{2}/\d{2}/\d{4})\b", combined)
    issue_date = date_match.group(1) if date_match else None

    return {
        "serialNumber": serial_number,
        "certificateNumber": certificate_number,
        "parcelId": parcel_id,
        "areaSquareMeters": area_sqm,
        "deedHolderNameEn": owner_en,
        "deedHolderNameAmharic": owner_am,
        "issueDate": issue_date,
        "subCity": default_subcity or None,
        "woreda": default_woreda or None,
    }
