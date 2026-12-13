# Updated combat rules

- Normal ground vine attacks chain a regular whip into a grounded sweep; there is one recovery after the second strike. Reflection or a normal interrupt cancels the pending follow-up. Air attacks and close-range counter retain their separate roles.
- The second strike uses the lower casting pose, follows a steep path from the hand onto the ground, and damages at the heroine's feet. A lavender ground line warns before it strikes. Jump clearance is 28 pixels; guard and dash invulnerability do not defeat the ground sweep. Existing post-damage invulnerability still protects against repeated hits.
- The grief pool remains 30 hits for existing difficulty, displayed as 100–0 percent. Crossing to 15 hits (50 percent) queues the first flower rain; the half-health cast takes priority after hit reaction and cannot be erased by ordinary hits. It respects an active reflected stagger. Subsequent rain follows the existing second-phase timing.
- Each effective flower hit costs one health and roots movement/action input for 0.65 seconds; gravity still lands an airborne heroine. One-second post-damage protection prevents a flower cluster from continuously resetting the root or removing multiple hearts at once.
- Umbrella reflection of a regular vine damages the boss once, cancels its follow-up and forces a one-second stagger after hit stop. It overrides close-counter armor. The umbrella releases immediately so the heroine can approach and attack. Pursuit hits do damage but cannot provoke a counter, push the boss away, or restart the guaranteed one-second timer.
- Hit stop remains 65 ms. New ground warning, root rings, reflection-opening caption, grief percentage and 50-percent marker explain the rules in play.

Verification: scripts/verify_wisteria_rules.gd, scripts/verify_chapter2.gd,
scripts/verify_wisteria_combat.gd. Rendered demo: scripts/capture_wisteria_combo.gd.
