// Prueba de carga con k6 (Fase 7): ~4 minutos contra /api para disparar el HPA.
// Uso: k6 run -e BASE_URL=http://<URL-DEL-ALB> load-test/load.js
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '30s', target: 20 },
    { duration: '3m', target: 60 },   // carga sostenida (>= 3 minutos)
    { duration: '30s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.05'],
    http_req_duration: ['p(95)<2000'],
  },
};

const BASE = __ENV.BASE_URL || 'http://localhost';

export default function () {
  // /api/load consume CPU; /api/products llega hasta la base de datos
  const r1 = http.get(`${BASE}/api/load?ms=80`);
  const r2 = http.get(`${BASE}/api/products`);
  check(r1, { 'load 200': (r) => r.status === 200 });
  check(r2, { 'products 200': (r) => r.status === 200 });
  sleep(0.1);
}
