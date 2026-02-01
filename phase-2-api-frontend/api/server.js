const http = require('http');
const port = process.env.PORT || 8080;
const apiMessage = process.env.API_MESSAGE || 'Hello from API';

const server = http.createServer((req, res) => {
  const url = req.url || '/';
  if (url === '/health' || url === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok' }));
    return;
  }
  if (url === '/api/hello' || url === '/api/hello/') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: apiMessage }));
    return;
  }
  res.writeHead(404);
  res.end();
});

server.listen(port, () => {
  console.log(`API listening on port ${port}`);
});
