/**
 * Shrinks a picked photo before upload: at most [max] px on its long side, JPEG at [quality], on a
 * white ground (product photos are often transparent PNGs). A phone photo of several MB becomes a
 * few tens of KB, which every shop then downloads once on a slow line.
 */
export async function shrinkImage(file, { max = 512, quality = 0.82 } = {}) {
  const bitmap = await createImageBitmap(file);
  const scale = Math.min(1, max / Math.max(bitmap.width, bitmap.height));
  const width = Math.max(1, Math.round(bitmap.width * scale));
  const height = Math.max(1, Math.round(bitmap.height * scale));

  const canvas = document.createElement("canvas");
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, width, height);
  ctx.drawImage(bitmap, 0, 0, width, height);
  bitmap.close?.();

  return new Promise((resolve, reject) =>
    canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error("تعذّر تجهيز الصورة."))), "image/jpeg", quality),
  );
}
