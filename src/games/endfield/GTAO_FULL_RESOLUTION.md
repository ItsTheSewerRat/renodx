# Full-resolution GTAO

Full Resolution GTAO runs independently of the Original / Improved GTAO selection. It defaults off and requires Vulkan and RenoDX Frame Gen Support. In-game frame generation may be off.

The addon builds a five-level linear-depth pyramid from scene depth. AO, visibility edges, temporal history and blur use scene resolution. The resolve writes into the game's full-resolution AO target. Toggle changes and replaced native history resources invalidate the cached history. Unsupported passes use native GTAO.

Compare the contact shadows around thin geometry with the toggle on and off, then pan or teleport and check that temporal history recovers.
