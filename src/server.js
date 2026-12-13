import { createApp } from './app.js';

const port = Number(process.env.PORT ?? 4000);

createApp().listen(4000, () => {
  console.log('Serveur demarre sur le port 4000');
});
