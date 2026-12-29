import express from 'express';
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

app.disable('x-powered-by');

// Health check for Render
app.get('/health', (_req, res) => {
  res.status(200).json({ status: 'ok', service: 'certibid-ai' });
});

// Mount API middleware BEFORE any body parser since it reads raw request streams.
app.use(createApiMiddleware());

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
