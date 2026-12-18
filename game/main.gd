extends Control

func _ready() -> void:
	resized.connect(_fit)
	_fit()

func _fit() -> void:
	$Sidebar/PanelArt.fit_to($Sidebar.size, Vector2(282,666))
	$Ticker/Strip.fit_to($Ticker.size, Vector2(1280,54))
