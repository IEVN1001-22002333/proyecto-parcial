import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const carpeta = path.join(path.dirname(fileURLToPath(import.meta.url)), 'dist', 'capn-checos', 'browser');
const puerto = 8080;
const apiHost = '127.0.0.1';
const apiPuerto = 5000;

const tipos = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.webmanifest': 'application/manifest+json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.woff2': 'font/woff2',
  '.woff': 'font/woff',
};

function enviarArchivo(res, ruta) {
  const extension = path.extname(ruta).toLowerCase();
  res.writeHead(200, { 'Content-Type': tipos[extension] || 'application/octet-stream' });
  fs.createReadStream(ruta).pipe(res);
}

function reenviarApi(req, res) {
  const peticion = http.request(
    {
      host: apiHost,
      port: apiPuerto,
      path: req.url,
      method: req.method,
      headers: { ...req.headers, host: `${apiHost}:${apiPuerto}` },
    },
    (respuesta) => {
      res.writeHead(respuesta.statusCode, respuesta.headers);
      respuesta.pipe(res);
    }
  );
  peticion.on('error', () => {
    res.writeHead(502, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'No se pudo conectar con la API' }));
  });
  req.pipe(peticion);
}

const servidor = http.createServer((req, res) => {
  if (req.url.startsWith('/api')) {
    reenviarApi(req, res);
    return;
  }

  const urlLimpia = decodeURIComponent(req.url.split('?')[0]);
  const ruta = path.normalize(path.join(carpeta, urlLimpia));

  if (!ruta.startsWith(carpeta)) {
    res.writeHead(403);
    res.end();
    return;
  }

  if (fs.existsSync(ruta) && fs.statSync(ruta).isFile()) {
    enviarArchivo(res, ruta);
    return;
  }

  enviarArchivo(res, path.join(carpeta, 'index.html'));
});

servidor.listen(puerto, '0.0.0.0', () => {
  console.log(`PWA lista en http://localhost:${puerto}`);
});
