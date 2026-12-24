extends Area2D

signal scored
signal hit(body)

func _on_body_entered(body):
	hit.emit(body)

func _on_score_area_body_entered(body: Node2D) -> void:
	scored.emit()
