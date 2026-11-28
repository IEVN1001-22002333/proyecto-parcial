export function urlFoto(ruta: string | null | undefined): string | null {
  if (!ruta) {
    return null;
  }
  const nombre = ruta.split('/').pop();
  return `fotos/${nombre}`;
}
