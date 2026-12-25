# LibrePhotos' exif service calls the PyExifTool 0.4 API (start, get_tag),
# but its image ships PyExifTool 0.5, where those are gone. Without this,
# every photo loses its date, GPS and rating. This does what 0.4's
# get_tag did, on the 0.5 API.
def get_tag(et, tag, file):
    try:
        result = et.execute_json("-" + tag, file)
    except Exception:
        return None
    if not result:
        return None
    values = [v for k, v in result[0].items() if k != "SourceFile"]
    return values[0] if values else None
