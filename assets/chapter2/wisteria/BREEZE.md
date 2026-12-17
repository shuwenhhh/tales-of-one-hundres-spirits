# Ambient wisteria breeze

The courtyard uses `breeze.gdshader` for a subtle sway anchored near each painted flower group's attachment point. The main movement has a period of about 5.6 seconds, with a slower secondary breeze. Offsets peak near 2 pixels at the 960 × 540 game viewport. Spatial masks and a blossom-color gate keep the trunk and architecture still. This is a localized shader effect on the painted background, not a separate sprite animation for every raceme.

`scripts/wisteria_breeze.gd` draws seven small decorative petals behind the actors. Their paths descend at 13–15 pixels per second, drift sideways, and flutter before fading above the floor. They have no collision or damage logic and do not enter Chapter Two's `shots` array. Each petal has a staggered 20–24 second cycle, giving the impression of occasional falling petals.

Chapter Two advances the effect during exploration, dialogue, battle and the peaceful ending. Pause and inventory freeze its clock. Its clock is independent of combat hit-stop. The existing combat `gust` parameter gently strengthens the sway.

Runtime verification checks pause and inventory freezing, unchanged health and combat shots, visible movement in the canopy, and fixed samples on the wall, architecture and floor. A rendered preview is saved under `art_review/chapter2/rain_dusk/wisteria-breeze.gif`.
