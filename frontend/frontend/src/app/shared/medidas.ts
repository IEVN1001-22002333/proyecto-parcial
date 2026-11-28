export function soloDecimal(evento: KeyboardEvent) {
  const teclasLibres = ['Backspace', 'Delete', 'Tab', 'Enter', 'ArrowLeft', 'ArrowRight', 'Home', 'End'];
  if (teclasLibres.includes(evento.key) || evento.ctrlKey || evento.metaKey) {
    return;
  }
  if (!/^[0-9.]$/.test(evento.key)) {
    evento.preventDefault();
  }
}
