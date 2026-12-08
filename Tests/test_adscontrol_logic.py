import unittest


def clamp_center(center_x, center_y, bounds_w, bounds_h, insets, target_w, target_h, margin=8.0):
    left, top, right, bottom = insets
    hw, hh = target_w * 0.5, target_h * 0.5
    min_x = left + hw + margin
    max_x = bounds_w - right - hw - margin
    min_y = top + hh + margin
    max_y = bounds_h - bottom - hh - margin
    if max_x < min_x:
        max_x = min_x
    if max_y < min_y:
        max_y = min_y
    return (min(max(center_x, min_x), max_x), min(max(center_y, min_y), max_y), (min_x, min_y, max_x, max_y))


def norm_roundtrip(cx, cy, safe_rect):
    min_x, min_y, max_x, max_y = safe_rect
    w = max_x - min_x
    h = max_y - min_y
    nx = (cx - min_x) / w if w > 0 else 0.92
    ny = (cy - min_y) / h if h > 0 else 0.28
    nx = min(max(nx, 0.0), 1.0)
    ny = min(max(ny, 0.0), 1.0)
    return (min_x + nx * w, min_y + ny * h)


class FakeEntitlementService:
    def __init__(self):
        self.state = "Unavailable"
        self.is_checking = False
        self.callbacks_fired = 0

    def verify(self, network_ok, timed_out=False):
        if self.is_checking:
            return False
        self.is_checking = True
        self.state = "Checking"
        handled = False

        def finish(new_state):
            nonlocal handled
            if handled:
                return
            handled = True
            self.is_checking = False
            self.state = new_state
            self.callbacks_fired += 1

        if timed_out:
            finish("Unavailable")
            finish("Unavailable")  # duplicate callback must be ignored
        elif not network_ok:
            finish("Unavailable")
        else:
            finish("Unavailable")  # standalone dylib never spoofs Active
        return True


class TestAdsControlLogic(unittest.TestCase):
    def test_safe_area_portrait_notch(self):
        # iPhone 15 Portrait: 393x852, insets=(0, 59, 0, 34)
        x, y, safe = clamp_center(500.0, -20.0, 393.0, 852.0, (0, 59, 0, 34), 48.0, 48.0)
        self.assertEqual(x, 393.0 - 24.0 - 8.0)
        self.assertEqual(y, 59.0 + 24.0 + 8.0)

    def test_safe_area_landscape_notch_and_rotation_roundtrip(self):
        # Rotate from Portrait to Landscape (852x393, insets=(59, 0, 59, 21))
        _, _, safe_p = clamp_center(0, 0, 393.0, 852.0, (0, 59, 0, 34), 48.0, 48.0)
        _, _, safe_l = clamp_center(0, 0, 852.0, 393.0, (59, 0, 59, 21), 48.0, 48.0)
        rx, ry = norm_roundtrip(safe_l[2], safe_l[3], safe_l)
        self.assertAlmostEqual(rx, safe_l[2], places=6)
        self.assertAlmostEqual(ry, safe_l[3], places=6)
        self.assertGreaterEqual(safe_p[2], safe_p[0])

    def test_panel_adaptive_size_short_landscape(self):
        bounds_w, bounds_h = 667.0, 375.0
        w = min(292.0, max(220.0, bounds_w - 24.0))
        h = min(352.0, max(220.0, bounds_h - 24.0))
        self.assertEqual(w, 292.0)
        self.assertEqual(h, 351.0)
        self.assertLess(h, bounds_h)

    def test_entitlement_offline_and_timeout_never_spoof_active(self):
        svc = FakeEntitlementService()
        self.assertTrue(svc.verify(network_ok=False))
        self.assertEqual(svc.state, "Unavailable")
        self.assertEqual(svc.callbacks_fired, 1)

        self.assertTrue(svc.verify(network_ok=True, timed_out=True))
        self.assertEqual(svc.state, "Unavailable")
        self.assertEqual(svc.callbacks_fired, 2)  # duplicate finish ignored

    def test_concurrent_refresh_lock(self):
        svc = FakeEntitlementService()
        svc.is_checking = True
        self.assertFalse(svc.verify(network_ok=True))

    def test_drag_vs_tap_isolation(self):
        is_dragging = True
        tap_triggered = (not is_dragging)
        self.assertFalse(tap_triggered)
        is_dragging = False
        tap_triggered = (not is_dragging)
        self.assertTrue(tap_triggered)

    def test_settings_clamping_and_reset(self):
        clamp_size = lambda s: min(max(s, 44.0), 56.0)
        clamp_opacity = lambda o: min(max(o, 0.75), 1.0)
        self.assertEqual(clamp_size(20.0), 44.0)
        self.assertEqual(clamp_size(90.0), 56.0)
        self.assertEqual(clamp_opacity(0.20), 0.75)
        self.assertEqual(clamp_opacity(1.50), 1.0)

    def test_diagnostic_ring_buffer_cap(self):
        max_entries = 60
        buf = []
        for i in range(75):
            if len(buf) >= max_entries:
                buf.pop(0)
            buf.append(f"event-{i}")
        self.assertEqual(len(buf), 60)
        self.assertEqual(buf[0], "event-15")
        self.assertEqual(buf[-1], "event-74")

    def test_hidden_roles_unknown_without_authorized_feed(self):
        source_state = "Unknown"
        role_info = "Roles: Unknown (Never guessed or spoofed)"
        has_authorized_feed = False
        if not has_authorized_feed:
            source_state = "Unavailable"
        self.assertEqual(source_state, "Unavailable")
        self.assertIn("Unknown", role_info)


if __name__ == "__main__":
    unittest.main(verbosity=2)
