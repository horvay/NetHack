class_name EquipmentScreen
extends InventoryScreen
## The classic equipment keys enter the shared pack at a gear slot.

func setup(game_screen: GameScreen) -> void:
	selected_slot = "mainHand"
	super.setup(game_screen)
