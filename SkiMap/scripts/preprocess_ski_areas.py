#!/usr/bin/env python3
"""
Pre-processes ski_areas.geojson into a lightweight ski_areas.json.

Reads the GeoJSON FeatureCollection, computes a centroid lat/lon from each
feature's geometry (Point, Polygon, or MultiPolygon), and writes a flat JSON
array of objects matching SkiArea.Item's Codable structure. All polygon
coordinate data is discarded.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Optional


def centroid_from_geometry(geometry: dict) -> tuple[float, float]:
    geo_type = geometry.get("type", "")
    coords = geometry.get("coordinates")

    if geo_type == "Point" and coords and len(coords) >= 2:
        return coords[1], coords[0]

    if geo_type == "Polygon" and coords:
        ring = coords[0] if coords else []
        if ring:
            lat = sum(p[1] for p in ring) / len(ring)
            lon = sum(p[0] for p in ring) / len(ring)
            return lat, lon

    if geo_type == "MultiPolygon" and coords:
        all_points = [p for polygon in coords for p in (polygon[0] if polygon else [])]
        if all_points:
            lat = sum(p[1] for p in all_points) / len(all_points)
            lon = sum(p[0] for p in all_points) / len(all_points)
            return lat, lon

    return 0.0, 0.0


def strip_statistics(stats: Optional[dict]) -> Optional[dict]:
    """Keep only the fields that SkiArea.Item's Codable types actually decode."""
    if not stats:
        return None

    result: dict = {}

    if stats.get("maxElevation") is not None:
        result["maxElevation"] = stats["maxElevation"]
    if stats.get("minElevation") is not None:
        result["minElevation"] = stats["minElevation"]

    runs = stats.get("runs")
    if runs:
        stripped_runs: dict = {}
        if runs.get("maxElevation") is not None:
            stripped_runs["maxElevation"] = runs["maxElevation"]
        if runs.get("minElevation") is not None:
            stripped_runs["minElevation"] = runs["minElevation"]
        by_activity = runs.get("byActivity")
        if by_activity:
            stripped_activities = {}
            for activity, activity_runs in by_activity.items():
                by_diff = activity_runs.get("byDifficulty")
                if by_diff:
                    stripped_diff = {}
                    for diff, diff_stats in by_diff.items():
                        entry: dict = {}
                        if diff_stats.get("count") is not None:
                            entry["count"] = diff_stats["count"]
                        if diff_stats.get("lengthInKm") is not None:
                            entry["lengthInKm"] = round(diff_stats["lengthInKm"], 2)
                        if entry:
                            stripped_diff[diff] = entry
                    if stripped_diff:
                        stripped_activities[activity] = {"byDifficulty": stripped_diff}
            if stripped_activities:
                stripped_runs["byActivity"] = stripped_activities
        if stripped_runs:
            result["runs"] = stripped_runs

    lifts = stats.get("lifts")
    if lifts:
        stripped_lifts: dict = {}
        if lifts.get("maxElevation") is not None:
            stripped_lifts["maxElevation"] = lifts["maxElevation"]
        if lifts.get("minElevation") is not None:
            stripped_lifts["minElevation"] = lifts["minElevation"]
        by_type = lifts.get("byType")
        if by_type:
            stripped_types = {}
            for lift_type, lift_stats in by_type.items():
                if lift_stats.get("count") is not None:
                    stripped_types[lift_type] = {"count": lift_stats["count"]}
            if stripped_types:
                stripped_lifts["byType"] = stripped_types
        if stripped_lifts:
            result["lifts"] = stripped_lifts

    return result if result else None


def transform_feature(feature: dict) -> dict:
    props = feature.get("properties", {})
    geometry = feature.get("geometry", {})
    lat, lon = centroid_from_geometry(geometry)

    return {
        "id": props.get("id", ""),
        "name": props.get("name"),
        "status": props.get("status"),
        "activities": props.get("activities", []),
        "websites": props.get("websites", []),
        "wikidataID": props.get("wikidataID"),
        "runConvention": props.get("runConvention"),
        "latitude": round(lat, 6),
        "longitude": round(lon, 6),
        "places": props.get("places", []),
        "sources": props.get("sources", []),
        "statistics": strip_statistics(props.get("statistics")),
    }


def main():
    script_dir = Path(__file__).parent
    input_path = script_dir / ".." / "Resources" / "ski_areas.geojson"
    output_path = script_dir / ".." / "Resources" / "ski_areas.json"

    input_path = input_path.resolve()
    output_path = output_path.resolve()

    if not input_path.exists():
        print(f"Error: input file not found: {input_path}", file=sys.stderr)
        sys.exit(1)

    print(f"Reading {input_path} ({input_path.stat().st_size / 1_000_000:.1f} MB)...")

    with open(input_path, "r", encoding="utf-8") as f:
        geojson = json.load(f)

    features = geojson.get("features", [])
    print(f"Processing {len(features)} features...")

    items = [transform_feature(f) for f in features]

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(items, f, ensure_ascii=False, separators=(",", ":"))

    size_mb = output_path.stat().st_size / 1_000_000
    print(f"Wrote {output_path} ({size_mb:.1f} MB, {len(items)} items)")


if __name__ == "__main__":
    main()
