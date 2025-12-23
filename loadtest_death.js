import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '30s', target: 10 },
    { duration: '1m', target: 50 },
    { duration: '1m', target: 100 },
    { duration: '1m', target: 200 },
    { duration: '1m', target: 300 },
    { duration: '1m', target: 400 },
    { duration: '1m', target: 500 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'],
    http_req_failed: ['rate<0.01'],
  },
};

const BASE = 'http://77.105.182.79';
const HOST = 'student10-api.autobase.tech';

const HEADERS = { Host: HOST };

export default function () {
  const forecast = http.get(`${BASE}/WeatherForecast`, { headers: HEADERS });
  check(forecast, { 'forecast 200': (r) => r.status === 200 });

  const citiesRes = http.get(`${BASE}/Cities`, { headers: HEADERS });
  const cities = citiesRes.json();
  const cityId = Array.isArray(cities) && cities.length > 0 ? cities[0].id : null;
  check(citiesRes, {
    'cities 200': (r) => r.status === 200,
    'cities non-empty': () => cityId !== null,
  });

  if (cityId !== null) {
    const cityRes = http.get(`${BASE}/Cities/${cityId}`, { headers: HEADERS });
    check(cityRes, {
      'city 200': (r) => r.status === 200,
      'city has id': (r) => r.json('id') !== undefined,
    });
  }

  sleep(0.05);
}
