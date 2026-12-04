extends SceneTree
## Monta o clipes.pck do navegador (decisão do Julio 2026-12-04, AS-01): os
## quadros de assets/tutorial (já importados) num pacote à parte, que o jogo Web
## baixa na 1ª vez que um clipe toca (scripts/ui/clipes_web.gd). O preset "Web"
## deixa a pasta de fora (exclude_filter).
## Uso (depois do import): godot --headless --path . -s tools/pacote_clipes.gd -- SAIDA.pck

const PASTA := "res://assets/tutorial"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("uso: -s tools/pacote_clipes.gd -- SAIDA.pck")
		quit(1)
		return
	var pk := PCKPacker.new()
	if pk.pck_start(args[0]) != OK:
		printerr("CLIPES: não abriu ", args[0])
		quit(1)
		return
	var n := 0
	var faltou := 0
	for sub in DirAccess.get_directories_at(PASTA):
		var dir := PASTA + "/" + sub
		for arq in DirAccess.get_files_at(dir):
			if not arq.ends_with(".jpg.import"):
				continue
			var imp := dir + "/" + arq
			var cfg := ConfigFile.new()
			if cfg.load(imp) != OK:
				faltou += 1
				continue
			var ctex := str(cfg.get_value("remap", "path", ""))
			if ctex == "" or not FileAccess.file_exists(ctex):
				faltou += 1
				continue
			pk.add_file(imp, ProjectSettings.globalize_path(imp))
			pk.add_file(ctex, ProjectSettings.globalize_path(ctex))
			n += 1
	pk.flush()
	print("CLIPES: %d quadros em %s (%d sem importar)" % [n, args[0], faltou])
	quit(1 if n == 0 or faltou > 0 else 0)
