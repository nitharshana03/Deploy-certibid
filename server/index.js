import express from 'express';
import http from 'http';
import https from 'https';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';
import { createApiMiddleware } from './apiMiddleware.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT_DIR = path.resolve(__dirname, '..');
const DIST_DIR = path.join(ROOT_DIR, 'dist');

const app = express();
const PORT = Number(process.env.PORT) || 3000;
const API_GATEWAY_URL = (process.env.API_GATEWAY_URL || '').trim().replace(/\/+$/, '');

app.disable('x-powered-by');

// Health check for Render
app.get('/health', (_req, res) => {
  res.status(200).json({
    status: 'ok',
    service: 'certibid-ai',
    mode: API_GATEWAY_URL ? 'spring-boot-proxy' : 'demo-express',
    gatewayConfigured: Boolean(API_GATEWAY_URL),
  });
});

// Stream-based reverse proxy to the live Spring Boot API Gateway
function createGatewayProxy(targetBaseUrl) {
  const targetUrl = new URL(targetBaseUrl);
  const client = targetUrl.protocol === 'https:' ? https : http;

  return (req, res, next) => {
    if (!req.url.startsWith('/api/')) {
      return next();
    }

    const proxyPath = (targetUrl.pathname === '/' ? '' : targetUrl.pathname.replace(/\/+$/, '')) + req.url;
    const headers = { ...req.headers, host: targetUrl.host };

    const proxyReq = client.request(
      {
        protocol: targetUrl.protocol,
        hostname: targetUrl.hostname,
        port: targetUrl.port || (targetUrl.protocol === 'https:' ? 443 : 80),
        method: req.method,
        path: proxyPath,
        headers,
        timeout: 60000,
      },
      (proxyRes) => {
        res.status(proxyRes.statusCode || 502);
        Object.entries(proxyRes.headers).forEach(([key, value]) => {
          if (value !== undefined && key.toLowerCase() !== 'transfer-encoding') {
            res.setHeader(key, value);
          }
        });
        proxyRes.pipe(res);
      }
    );

    proxyReq.on('timeout', () => {
      proxyReq.destroy(new Error('Gateway timeout'));
    });

    proxyReq.on('error', (err) => {
      console.error('API Gateway proxy error:', err.message);
      if (!res.headersSent) {
        res.status(503).json({
          message: 'Backend service is waking up or temporarily unreachable. Please retry in a few seconds.',
          error: err.message,
        });
      }
    });

    req.pipe(proxyReq);
  };
}

// Mount either the real Spring Boot API Gateway proxy OR the built-in demo API middleware.
// Both read raw request streams, so no express.json() parser is mounted before them.
if (API_GATEWAY_URL) {
  console.log(`Proxying /api/* requests to live API Gateway: ${API_GATEWAY_URL}`);
  app.use(createGatewayProxy(API_GATEWAY_URL));
} else {
  console.log('API_GATEWAY_URL not set; using built-in Express demo API middleware.');
  app.use(createApiMiddleware());
}

// Serve Vite production build
if (fs.existsSync(DIST_DIR)) {
  app.use(express.static(DIST_DIR, { index: false }));

  // SPA fallback for React Router (BrowserRouter)
  app.get('*', (req, res) => {
    if (req.path.startsWith('/api/')) {
      return res.status(404).json({ message: 'API route not found' });
    }
    res.sendFile(path.join(DIST_DIR, 'index.html'));
  });
} else {
  app.get('/', (_req, res) => {
    res.status(503).send('Frontend build not found. Run npm run build first.');
  });
}

app.listen(PORT, '0.0.0.0', () => {
  console.log(`CertiBid AI server running on http://0.0.0.0:${PORT}`);
});
