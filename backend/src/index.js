const app = require('./app');
const connectDB = require('./config/db');
const env = require('./config/env');

const start = async () => {
  await connectDB();

  app.listen(env.PORT, () => {
    console.log(`------------------------------------------`);
    console.log(`Server running in ${env.NODE_ENV} mode`);
    console.log(`Port: ${env.PORT}`);
    console.log(`Health: http://localhost:${env.PORT}/api/v1/health`);
    console.log(`------------------------------------------`);
  });
};

start().catch((err) => {
  console.error('Failed to start server:', err.message);
  process.exit(1);
});
