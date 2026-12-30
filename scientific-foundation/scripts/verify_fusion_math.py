#!/usr/bin/env python3
"""
FarmLens Mathematical Audit Verification Script
===============================================
Reproduces the established mathematical defect in the legacy linear fusion rule:
    R_legacy = 0.6 * c + 0.4 * S
where c is top-class confidence regardless of whether the class is Healthy or Diseased,
and S is normalized soil stress in [0, 1], with alarm threshold R >= 0.50.

Compares against the repaired FarmLens Visual Concern definition:
    V = sum(p_k for k in Disease classes) = 1 - p_healthy (in healthy-dominant cases).
"""

ALARM_THRESHOLD = 0.50
W_VISION = 0.60
W_SOIL = 0.40


def legacy_risk_score(top_class_confidence: float, soil_stress: float) -> float:
    """Legacy prototype rule that ignored whether top_class was Healthy or Diseased."""
    return W_VISION * top_class_confidence + W_SOIL * soil_stress


def repaired_visual_concern(disease_class_probs: list[float]) -> float:
    """FarmLens repaired Visual Concern (V): sums ONLY supported disease class probabilities."""
    return sum(disease_class_probs)


def main() -> None:
    threshold_c = ALARM_THRESHOLD / W_VISION
    print("=== FarmLens Mathematical Audit Verification ===")
    print(f"Legacy Rule: R_legacy = {W_VISION}*c + {W_SOIL}*S  (Alarm if R >= {ALARM_THRESHOLD})")
    print(f"At S = 0.0 (zero soil stress), ANY healthy confidence c >= {threshold_c:.4f} fires a FALSE ALARM!\n")

    header = (
        f"{'Healthy Conf (c)':>16} | {'Soil (S)':>8} | {'R_legacy':>9} | "
        f"{'Legacy Alarm?':>15} | {'FarmLens V (max)':>16} | {'FarmLens Alarm?':>15}"
    )
    print(header)
    print("-" * len(header))

    test_cases = [0.60, 0.80, 0.8334, 0.84, 0.90, 0.99]
    for c in test_cases:
        s = 0.0
        r_leg = legacy_risk_score(c, s)
        leg_alarm = "YES (FALSE)" if r_leg >= ALARM_THRESHOLD else "No"
        v_max = repaired_visual_concern([round(1.0 - c, 6)])
        fl_alarm = "No (Safe)" if v_max < ALARM_THRESHOLD else "Review"
        print(
            f"{c:>16.4f} | {s:>8.2f} | {r_leg:>9.4f} | "
            f"{leg_alarm:>15} | {v_max:>16.4f} | {fl_alarm:>15}"
        )

    r_99 = legacy_risk_score(0.99, 0.0)
    v_99 = repaired_visual_concern([0.01])
    assert abs(r_99 - 0.594) < 1e-9, f"Expected 0.594, got {r_99}"
    assert abs(v_99 - 0.01) < 1e-9, f"Expected 0.01, got {v_99}"
    reduction_pct = (1.0 - (v_99 / r_99)) * 100.0
    print(
        f"\n[VERIFIED] 99%-healthy plant (S=0): R_legacy = {r_99:.3f} (FALSE ALARM) "
        f"-> FarmLens V = {v_99:.2f} ({reduction_pct:.1f}% false-risk drop)."
    )


if __name__ == "__main__":
    main()
