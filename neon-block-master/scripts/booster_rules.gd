extends RefCounted
const LIMITS := {"reward_refills_per_run":2}
const TYPES := ["hammer","shuffle","rotate","undo"]
static func useful(board, kind: String) -> bool:
	if board==null or board.ended or board.completion_recorded: return false
	match kind:
		"undo": return board.can_undo()
		"rotate": return [0,1,2].any(func(slot):return board.can_rotate(slot))
		"hammer": return board.mode!="daily" and board.cells.any(func(cell):return cell!=0) and (board.mode!="campaign" or not board.Campaign.won(board))
		"shuffle": return board.mode in ["classic","time"] and not board.cells.all(func(cell):return cell!=0)
	return false
static func inventory_defaults() -> Dictionary:
	return {"rotate":1,"undo":0,"trial_granted":true}
static func metrics_defaults() -> Dictionary:
	var result: Dictionary={}
	for kind in TYPES: result[kind]={"offers":0,"clicks":0,"shown":0,"awarded":0,"used":0}
	return result
