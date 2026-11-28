// La API se busca en el MISMO equipo desde el que se abrió la app:
//  - abierta como http://localhost:4200        -> http://localhost:5000/api
//  - abierta como http://192.168.1.50:4200     -> http://192.168.1.50:5000/api  (red local / celular)
//  - abierta desde un dominio real (producción) -> /api  (proxy inverso hacia Flask)
const { hostname } = window.location;
const enRedLocal = hostname === 'localhost' || /^\d{1,3}(\.\d{1,3}){3}$/.test(hostname);

export const environment = {
  production: false,
  apiUrl: enRedLocal ? `http://${hostname}:5000/api` : '/api',
};
