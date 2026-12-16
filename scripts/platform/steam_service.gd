extends RefCounted
# The offline game never loads Steamworks. Replace this adapter after obtaining an AppID.
func available(): return false
func unlock_achievement(_tag): return ERR_UNAVAILABLE
func sync_cloud(_path): return ERR_UNAVAILABLE
func submit_score(_level,_time): return ERR_UNAVAILABLE
func input_handles(): return []
func invite_remote(): return ERR_UNAVAILABLE
