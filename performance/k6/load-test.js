import http from 'k6/http';
import { check, group, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Metricas personalizadas
const loginErrorRate = new Rate('login_error_rate');
const loginDuration = new Trend('login_duration_ms');
const proyectosDuration = new Trend('proyectos_duration_ms');

// URLs objetivo configurables por variable de entorno (entorno propio autorizado)
const FRONTEND_URL = __ENV.TARGET_FRONTEND_URL || 'https://frontend-production-a27fe9cf.up.railway.app';
const BACKEND_URL = __ENV.TARGET_BACKEND_URL || 'https://backend-production-08218ac4.up.railway.app';
const TEST_EMAIL = __ENV.TEST_EMAIL || 'mildred1234@gmail.com';
const TEST_PASS = __ENV.TEST_PASS || '1234';

// Escenario controlado con limites seguros de recursos
export const options = {
  stages: [
    { duration: '10s', target: 5 },   // Calentamiento gradual
    { duration: '20s', target: 15 },  // Carga nominal sostenida
    { duration: '10s', target: 20 },  // Pico controlado
    { duration: '10s', target: 0 },   // Enfriamiento (ramp-down)
  ],
  thresholds: {
    http_req_failed: ['rate<0.05'],        // Menos del 5% de errores
    http_req_duration: ['p(95)<2500'],     // Percentil 95 menor a 2.5 segundos
    login_error_rate: ['rate<0.05'],       // Flujo de login integrado < 5% fallos
    checks: ['rate>0.95'],                 // >95% de aserciones exitosas
  },
};

export default function () {
  const jsonHeaders = { headers: { 'Content-Type': 'application/json' } };

  group('1. Health & Observabilidad (Actuator)', () => {
    const resBackendHealth = http.get(`${BACKEND_URL}/actuator/health`, {
      tags: { endpoint: 'backend_health' },
    });
    check(resBackendHealth, {
      'Backend /actuator/health HTTP 200': (r) => r.status === 200,
      'Backend status UP': (r) => r.body && r.body.includes('"UP"'),
    });

    const resFrontendHealth = http.get(`${FRONTEND_URL}/actuator/health`, {
      tags: { endpoint: 'frontend_health' },
    });
    check(resFrontendHealth, {
      'Frontend /actuator/health HTTP 200': (r) => r.status === 200,
      'Frontend posee X-Correlation-Id': (r) => Boolean(r.headers['X-Correlation-Id']),
    });
  });

  group('2. Interfaz Web Frontend (/login)', () => {
    const resLoginView = http.get(`${FRONTEND_URL}/login`, {
      tags: { endpoint: 'frontend_login_view' },
    });
    check(resLoginView, {
      'Vista /login HTTP 200': (r) => r.status === 200,
      'Vista /login contiene formulario': (r) => r.body && r.body.includes('Iniciar'),
    });
  });

  group('3. Flujo Integrado Completo (Frontend -> Backend -> MySQL)', () => {
    const payload = JSON.stringify({
      correo_electronico: TEST_EMAIL,
      contrasena: TEST_PASS,
    });
    const resLogin = http.post(`${FRONTEND_URL}/verificarLogin`, payload, {
      headers: { 'Content-Type': 'application/json' },
      tags: { endpoint: 'frontend_verificar_login' },
    });
    loginDuration.add(resLogin.timings.duration);
    const loginOk = check(resLogin, {
      'POST /verificarLogin HTTP 200': (r) => r.status === 200,
      'POST /verificarLogin retorna usuario autenticado': (r) => {
        try {
          const body = JSON.parse(r.body);
          return body && body.nombre && body.nombre !== '000';
        } catch (e) {
          return false;
        }
      },
    });
    loginErrorRate.add(!loginOk);
  });

  group('4. API REST Backend -> MySQL (/buscarProyectos)', () => {
    const resProyectos = http.post(`${BACKEND_URL}/buscarProyectos`, '{}', {
      headers: jsonHeaders.headers,
      tags: { endpoint: 'backend_buscar_proyectos' },
    });
    proyectosDuration.add(resProyectos.timings.duration);
    check(resProyectos, {
      'POST /buscarProyectos HTTP 200': (r) => r.status === 200,
      'POST /buscarProyectos retorna JSON array': (r) => r.body && r.body.trim().startsWith('['),
    });
  });

  sleep(0.5);
}

export function handleSummary(data) {
  const outPath = __ENV.SUMMARY_OUT || 'evidencias_entrega/unidad3/rendimiento/k6_summary.json';
  const m = data.metrics;
  const summaryText = [
    '',
    '====================================================================',
    '  RESUMEN PRUEBA DE CARGA CONTROLADA - k6 (Admin Proyectos Cloud)',
    '====================================================================',
    `  Total Requests : ${m.http_reqs.values.count} (${m.http_reqs.values.rate.toFixed(2)} req/s)`,
    `  Iteraciones    : ${m.iterations.values.count}`,
    `  HTTP Failed    : ${(m.http_req_failed.values.rate * 100).toFixed(2)}%`,
    `  Checks Passed  : ${(m.checks.values.rate * 100).toFixed(2)}%`,
    `  Latencia avg   : ${m.http_req_duration.values.avg.toFixed(2)} ms`,
    `  Latencia p(95) : ${m.http_req_duration.values['p(95)'].toFixed(2)} ms`,
    `  Login p(95)    : ${m.login_duration_ms.values['p(95)'].toFixed(2)} ms (Error: ${(m.login_error_rate.values.rate * 100).toFixed(2)}%)`,
    `  Reporte JSON   : ${outPath}`,
    '====================================================================',
    '',
  ].join('\n');

  return {
    stdout: summaryText,
    [outPath]: JSON.stringify(data, null, 2),
  };
}
