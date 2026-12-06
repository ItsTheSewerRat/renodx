# Tone mapping and scene grading

The LUT builder captures graded AP1 color before the native tone curve. The addon rebuilds its lookup table when the source LUT or grading settings change. Scene shaders sample the finished table. The selected curve is followed by the game's 0.93 AP1 saturation factor and AP1-to-BT.709 conversion.

Vanilla uses the game's fitted ACES curve and SDR clipping. Vanilla Extended extends the highlight range. PsychoV35 controls exposure, highlights, shadows, contrast and saturation inside its tone mapper. Highlights and contrast are neutral at 50.

Scene Grading blends the transformed color with the scene input. Vanilla always uses the full LUT. The two color correction methods default to Hue Shift / Per Channel Blowout of 100 / 75 for Vanilla Extended and 100 / 45 for PsychoV35. Presets and Reset apply these defaults. Auto Correction Defaults also applies them when switching tone mapper or correction method.
