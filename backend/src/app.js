const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const { sanitize: mongoSanitize } = require('express-mongo-sanitize');
const morgan = require('morgan');
const swaggerUi = require('swagger-ui-express');
const swaggerSpec = require('./config/swagger');
const { globalLimiter, authLimiter } = require('./config/security');
require('./config/cloudinary');
const { API_PREFIX } = require('./config/constants');
const router = require('./routes');
const errorMiddleware = require('./middlewares/error.middleware');
const notFoundMiddleware = require('./middlewares/notFound.middleware');

const app = express();

app.use(helmet());
app.use(cors());

app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

app.use((req, _res, next) => {
  if (req.body) req.body = mongoSanitize(req.body);
  next();
});

app.use(`${API_PREFIX}/auth`, authLimiter);
app.use(API_PREFIX, globalLimiter);

if (process.env.NODE_ENV !== 'production') {
  app.use(morgan('dev'));
}

app.use(
  '/api/docs',
  swaggerUi.serve,
  swaggerUi.setup(swaggerSpec, {
    customSiteTitle: 'HR App API Docs',
    swaggerOptions: {
      persistAuthorization: true,
      displayRequestDuration: true,
      docExpansion: 'list',
      filter: true,
    },
  })
);

app.use(API_PREFIX, router);

app.use(notFoundMiddleware);
app.use(errorMiddleware);

module.exports = app;
