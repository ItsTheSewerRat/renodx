# Dialogue and HUD controls

Under UI Controls, the dialogue settings independently hide the top fade, bottom fade and speaker name with its side lines. Subtitle text remains visible. The sprite shader identifies the gradients by atlas footprint and screen position. A recent dialogue fade gates the speaker mask.

The minimap overlay preserves HUD classification across teleport transitions so individual button, quest and minimap visibility rules continue to apply. To check changes, hide each group, teleport, then open a menu and enter dialogue. Check the three dialogue controls independently with a multiline subtitle.
