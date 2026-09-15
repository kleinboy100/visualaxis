ALTER TABLE public.order_items DROP CONSTRAINT IF EXISTS order_items_photo_id_fkey;
ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_photo_id_fkey
  FOREIGN KEY (photo_id) REFERENCES public.photos(id) ON DELETE SET NULL;

-- Backfill snapshots for any purchased item still missing them.
UPDATE public.order_items oi
SET photo_path = COALESCE(oi.photo_path, p.preview_path),
    photo_original_path = COALESCE(oi.photo_original_path, p.original_path),
    photo_title = COALESCE(oi.photo_title, p.title),
    photo_code = COALESCE(oi.photo_code, p.code)
FROM public.photos p
WHERE p.id = oi.photo_id
  AND (oi.photo_path IS NULL OR oi.photo_original_path IS NULL);