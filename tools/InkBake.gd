extends SceneTree
## Compile the original high-resolution plate into a neutral, tintable
## coverage atlas. This also builds its mipmaps for the smaller drawings.
const PRINTS := preload("res://assets/art/estampas.png")

func _init() -> void:
	var sheet := PRINTS.get_image()
	if sheet.is_compressed():
		sheet.decompress()
	sheet.clear_mipmaps()
	sheet.convert(Image.FORMAT_L8)
	var brightness := sheet.get_data()
	var film := PackedByteArray()
	film.resize(brightness.size()*2)
	for i in brightness.size():
		film[2*i] = 255
		film[2*i+1] = clampi((246-brightness[i])*13/10,0,255)
	var layer := Image.create_from_data(sheet.get_width(),sheet.get_height(),false,Image.FORMAT_LA8,film)
	layer.generate_mipmaps()
	var status := ResourceSaver.save(ImageTexture.create_from_image(layer),"res://assets/art/tinta.res",ResourceSaver.FLAG_COMPRESS)
	print("INK ",sheet.get_size()," • ",error_string(status))
	quit(status)
