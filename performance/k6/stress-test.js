import http from 'k6/http';
import { check, sleep } from 'k6';

// Escenario de estres controlado (solo para entornos propios autorizados)
const FRONTEND_URL = __ENV.TARGET_FRONTEND_URL || 'https://frontend-production-a27fe9cf.up.railway.app';
const BACKEND_URL = __ENV.TARGET_BACKEND_URL || 'https://backend-production-08218ac4.up.railway.app';

export const options = {
  stages: [
    { duration: '10s', target: 10 },
    { duration: '15s', target: 25 },
    { duration: '10s', target: 30 },
    { duration: '10s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.10'],
    http_req_duration: ['p(95)<4000'],
  },
};

export default function () {
  const res1 = http.get(`${FRONTEND_URL}/login`);
  check(res1, { 'GET /login 200': (r) => r.status === 200 });

  const res2 = http.get(`${BACKEND_URL}/actuator/health`);
  check(res2, { 'GET /actuator/health 200': (r) => r.status === 200 });

  sleep(0.3);
}
