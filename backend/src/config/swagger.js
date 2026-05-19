const swaggerJsdoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'HR App API',
      version: '1.0.0',
      description:
        'Employee-first HR short-video hiring platform API. Employees upload short videos as job applications. Companies browse and shortlist candidates.',
      contact: {
        name: 'HR App',
      },
    },
    servers: [
      {
        url: '/api/v1',
        description: 'Development server',
      },
    ],
    components: {
      securitySchemes: {
        BearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Enter your JWT token. Get one from POST /auth/register or POST /auth/login.',
        },
      },
      schemas: {
        CompanyProfile: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            user: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            companyName: { type: 'string', example: 'Acme Inc.' },
            industry: { type: 'string', example: 'Software Development' },
            description: { type: 'string', example: 'We build great products.' },
            website: { type: 'string', example: 'https://acme.com' },
            location: { type: 'string', example: 'Istanbul, Turkey' },
            size: { type: 'string', enum: ['1-10', '11-50', '51-200', '201-500', '500+'], example: '11-50' },
            logo: { type: 'string', nullable: true, example: null },
            foundedYear: { type: 'integer', nullable: true, example: 2018 },
            isProfileCompleted: { type: 'boolean', example: false },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        UpdateCompanyProfileRequest: {
          type: 'object',
          minProperties: 1,
          properties: {
            companyName: { type: 'string', minLength: 1, maxLength: 150, example: 'Acme Inc.' },
            industry: { type: 'string', maxLength: 100, example: 'Software Development' },
            description: { type: 'string', maxLength: 2000, example: 'We build great products.' },
            website: { type: 'string', format: 'uri', example: 'https://acme.com' },
            location: { type: 'string', maxLength: 150, example: 'Istanbul, Turkey' },
            size: { type: 'string', enum: ['1-10', '11-50', '51-200', '201-500', '500+'], example: '11-50' },
            foundedYear: { type: 'integer', minimum: 1800, nullable: true, example: 2018 },
          },
        },
        Notification: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            recipient: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            type: { type: 'string', enum: ['application', 'job', 'video', 'system'], example: 'application' },
            title: { type: 'string', example: 'Application Viewed' },
            message: { type: 'string', example: 'CloudStack Ltd. has viewed your application.' },
            data: { type: 'object', example: { jobTitle: 'Node.js Backend Developer' } },
            isRead: { type: 'boolean', example: false },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        SavedJob: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            employee: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            job: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                title: { type: 'string', example: 'Flutter Developer' },
                companyName: { type: 'string', example: 'MobileCraft Inc.' },
                location: { type: 'string', example: 'Remote' },
                type: { type: 'string', example: 'full-time' },
                status: { type: 'string', example: 'open' },
                skills: { type: 'array', items: { type: 'string' }, example: ['Flutter', 'Dart'] },
                salaryMin: { type: 'number', nullable: true, example: 60000 },
                salaryMax: { type: 'number', nullable: true, example: 90000 },
                currency: { type: 'string', example: 'USD' },
              },
            },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        Application: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            employee: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            job: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                title: { type: 'string', example: 'Flutter Developer' },
                companyName: { type: 'string', example: 'MobileCraft Inc.' },
                location: { type: 'string', example: 'Remote' },
                type: { type: 'string', example: 'full-time' },
              },
            },
            video: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                title: { type: 'string', example: 'My Flutter Developer Intro' },
                thumbnailUrl: { type: 'string' },
                duration: { type: 'number', example: 45 },
              },
            },
            coverMessage: { type: 'string', example: 'I am very excited about this opportunity.' },
            status: {
              type: 'string',
              enum: ['submitted', 'viewed', 'shortlisted', 'rejected'],
              example: 'submitted',
            },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CompanyApplication: {
          type: 'object',
          description: 'Application as seen by the company — includes populated employee, job, and video fields.',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            employee: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                fullName: { type: 'string', example: 'John Doe' },
                email: { type: 'string', example: 'john@example.com' },
                avatar: { type: 'string', nullable: true, example: null },
              },
            },
            job: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                title: { type: 'string', example: 'Flutter Developer' },
                companyName: { type: 'string', example: 'Acme Inc.' },
                location: { type: 'string', example: 'Remote' },
                type: { type: 'string', example: 'full-time' },
              },
            },
            video: {
              type: 'object',
              properties: {
                _id: { type: 'string' },
                title: { type: 'string', example: 'My Flutter Developer Intro' },
                videoUrl: { type: 'string', example: 'https://res.cloudinary.com/...' },
                thumbnailUrl: { type: 'string', nullable: true },
                duration: { type: 'number', example: 45 },
                skills: { type: 'array', items: { type: 'string' }, example: ['Flutter', 'Dart'] },
              },
            },
            coverMessage: { type: 'string', example: 'I am very excited about this opportunity.' },
            status: {
              type: 'string',
              enum: ['submitted', 'viewed', 'shortlisted', 'rejected'],
              example: 'submitted',
            },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        UpdateApplicationStatusRequest: {
          type: 'object',
          required: ['status'],
          properties: {
            status: {
              type: 'string',
              enum: ['viewed', 'shortlisted', 'rejected'],
              example: 'shortlisted',
              description: 'New status. Cannot be set back to "submitted".',
            },
          },
        },
        Job: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            title: { type: 'string', example: 'Flutter Developer' },
            description: { type: 'string', example: 'We are looking for an experienced Flutter developer...' },
            companyName: { type: 'string', example: 'MobileCraft Inc.' },
            location: { type: 'string', example: 'Remote' },
            type: { type: 'string', enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'], example: 'full-time' },
            skills: { type: 'array', items: { type: 'string' }, example: ['Flutter', 'Dart', 'Firebase'] },
            salaryMin: { type: 'number', nullable: true, example: 60000 },
            salaryMax: { type: 'number', nullable: true, example: 90000 },
            currency: { type: 'string', example: 'USD' },
            status: { type: 'string', enum: ['open', 'closed'], example: 'open' },
            createdBy: { type: 'string', nullable: true, example: '664f1a2b3c4d5e6f7a8b9c0d' },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CreateJobRequest: {
          type: 'object',
          required: ['title', 'description', 'companyName'],
          properties: {
            title: { type: 'string', minLength: 2, maxLength: 200, example: 'Flutter Developer' },
            description: { type: 'string', minLength: 10, maxLength: 5000, example: 'We are looking for an experienced Flutter developer...' },
            companyName: { type: 'string', maxLength: 150, example: 'Acme Inc.' },
            location: { type: 'string', maxLength: 150, example: 'Remote' },
            type: { type: 'string', enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'], default: 'full-time', example: 'full-time' },
            skills: { type: 'array', items: { type: 'string' }, example: ['Flutter', 'Dart'] },
            salaryMin: { type: 'number', minimum: 0, nullable: true, example: 60000 },
            salaryMax: { type: 'number', minimum: 0, nullable: true, example: 90000 },
            currency: { type: 'string', maxLength: 10, default: 'USD', example: 'USD' },
            status: { type: 'string', enum: ['open', 'closed'], default: 'open', example: 'open' },
          },
        },
        UpdateJobRequest: {
          type: 'object',
          minProperties: 1,
          properties: {
            title: { type: 'string', minLength: 2, maxLength: 200, example: 'Senior Flutter Developer' },
            description: { type: 'string', minLength: 10, maxLength: 5000 },
            companyName: { type: 'string', maxLength: 150, example: 'Acme Inc.' },
            location: { type: 'string', maxLength: 150, example: 'Istanbul, Turkey' },
            type: { type: 'string', enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'] },
            skills: { type: 'array', items: { type: 'string' } },
            salaryMin: { type: 'number', minimum: 0, nullable: true },
            salaryMax: { type: 'number', minimum: 0, nullable: true },
            currency: { type: 'string', maxLength: 10 },
            status: { type: 'string', enum: ['open', 'closed'], example: 'closed' },
          },
        },
        Pagination: {
          type: 'object',
          properties: {
            page: { type: 'integer', example: 1 },
            limit: { type: 'integer', example: 10 },
            totalItems: { type: 'integer', example: 25 },
            totalPages: { type: 'integer', example: 3 },
            hasNextPage: { type: 'boolean', example: true },
            hasPrevPage: { type: 'boolean', example: false },
          },
        },
        ApiResponse: {
          type: 'object',
          properties: {
            success: { type: 'boolean', example: true },
            message: { type: 'string', example: 'Operation successful.' },
            data: { nullable: true },
            error: { nullable: true },
          },
        },
        ErrorResponse: {
          type: 'object',
          properties: {
            success: { type: 'boolean', example: false },
            message: { type: 'string', example: 'Something went wrong.' },
            data: { nullable: true, example: null },
            error: { nullable: true },
          },
        },
        User: {
          type: 'object',
          properties: {
            id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            fullName: { type: 'string', example: 'John Doe' },
            email: { type: 'string', format: 'email', example: 'john@example.com' },
            role: { type: 'string', enum: ['employee', 'company'], example: 'employee' },
            avatar: { type: 'string', nullable: true, example: null },
            isActive: { type: 'boolean', example: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        RegisterRequest: {
          type: 'object',
          required: ['fullName', 'email', 'password'],
          properties: {
            fullName: { type: 'string', minLength: 2, maxLength: 100, example: 'John Doe' },
            email: { type: 'string', format: 'email', example: 'john@example.com' },
            password: { type: 'string', minLength: 8, example: 'password123' },
            role: {
              type: 'string',
              enum: ['employee', 'company'],
              default: 'employee',
              description: 'Account role. Defaults to "employee" if omitted.',
              example: 'employee',
            },
          },
        },
        LoginRequest: {
          type: 'object',
          required: ['email', 'password'],
          properties: {
            email: { type: 'string', format: 'email', example: 'john@example.com' },
            password: { type: 'string', example: 'password123' },
          },
        },
        AuthResponse: {
          type: 'object',
          properties: {
            success: { type: 'boolean', example: true },
            message: { type: 'string', example: 'Logged in successfully.' },
            data: {
              type: 'object',
              properties: {
                token: {
                  type: 'string',
                  example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
                },
                user: { $ref: '#/components/schemas/User' },
              },
            },
            error: { nullable: true, example: null },
          },
        },
        EmployeeProfile: {
          type: 'object',
          properties: {
            id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            user: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            headline: { type: 'string', example: 'Flutter Developer' },
            bio: { type: 'string', example: 'Passionate mobile developer.' },
            skills: {
              type: 'array',
              items: { type: 'string' },
              example: ['Flutter', 'Dart', 'Node.js'],
            },
            location: { type: 'string', example: 'Istanbul, Turkey' },
            experienceLevel: {
              type: 'string',
              enum: ['student', 'junior', 'mid', 'senior'],
              example: 'mid',
            },
            education: { type: 'string', example: 'BSc Computer Science' },
            experience: { type: 'string', example: '3 years building mobile apps' },
            portfolioUrl: { type: 'string', example: 'https://johndoe.dev' },
            linkedinUrl: { type: 'string', example: 'https://linkedin.com/in/johndoe' },
            githubUrl: { type: 'string', example: 'https://github.com/johndoe' },
            phone: { type: 'string', example: '+90 555 123 4567' },
            isProfileCompleted: { type: 'boolean', example: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        Video: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            owner: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
            title: { type: 'string', example: 'My Flutter Developer Intro' },
            description: { type: 'string', example: 'A short intro about my mobile dev background.' },
            videoUrl: { type: 'string', example: 'https://res.cloudinary.com/demo/video/upload/v1/hr-app/videos/abc123.mp4' },
            cloudinaryPublicId: { type: 'string', example: 'hr-app/videos/abc123' },
            thumbnailUrl: { type: 'string', example: 'https://res.cloudinary.com/demo/video/upload/hr-app/videos/abc123.jpg' },
            duration: { type: 'number', example: 45 },
            skills: { type: 'array', items: { type: 'string' }, example: ['Flutter', 'Dart'] },
            visibility: { type: 'string', enum: ['public', 'private'], example: 'public' },
            status: { type: 'string', enum: ['active', 'archived'], example: 'active' },
            likesCount: { type: 'number', example: 0 },
            viewsCount: { type: 'number', example: 0 },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        EmployeeProfileUpdateRequest: {
          type: 'object',
          properties: {
            headline: { type: 'string', maxLength: 200, example: 'Flutter Developer' },
            bio: { type: 'string', maxLength: 2000, example: 'Passionate mobile developer.' },
            skills: {
              type: 'array',
              items: { type: 'string' },
              maxItems: 30,
              example: ['Flutter', 'Dart', 'Node.js'],
            },
            location: { type: 'string', maxLength: 100, example: 'Istanbul, Turkey' },
            experienceLevel: {
              type: 'string',
              enum: ['student', 'junior', 'mid', 'senior'],
              example: 'mid',
            },
            education: { type: 'string', example: 'BSc Computer Science' },
            experience: { type: 'string', example: '3 years building mobile apps' },
            portfolioUrl: { type: 'string', example: 'https://johndoe.dev' },
            linkedinUrl: { type: 'string', example: 'https://linkedin.com/in/johndoe' },
            githubUrl: { type: 'string', example: 'https://github.com/johndoe' },
            phone: { type: 'string', maxLength: 20, example: '+90 555 123 4567' },
          },
        },
      },
    },
    paths: {
      '/health': {
        get: {
          tags: ['Health'],
          summary: 'Health check',
          description: 'Returns server status and MongoDB connection state.',
          responses: {
            200: {
              description: 'Server is healthy',
              content: {
                'application/json': {
                  schema: {
                    type: 'object',
                    properties: {
                      success: { type: 'boolean', example: true },
                      message: { type: 'string', example: 'Server is healthy' },
                      data: {
                        type: 'object',
                        properties: {
                          status: { type: 'string', example: 'ok' },
                          environment: { type: 'string', example: 'development' },
                          timestamp: { type: 'string', format: 'date-time' },
                          uptime: { type: 'number', example: 42 },
                          database: {
                            type: 'object',
                            properties: {
                              status: { type: 'string', example: 'connected' },
                              readyState: { type: 'number', example: 1 },
                            },
                          },
                        },
                      },
                      error: { nullable: true, example: null },
                    },
                  },
                },
              },
            },
          },
        },
      },
      '/auth/register': {
        post: {
          tags: ['Auth'],
          summary: 'Register a new user (employee or company)',
          description: 'Creates a new user account and returns a JWT token. Role defaults to "employee" if not provided. Use `role: "company"` to register as a company.',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: { $ref: '#/components/schemas/RegisterRequest' },
              },
            },
          },
          responses: {
            201: {
              description: 'Registered successfully',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/AuthResponse' },
                },
              },
            },
            409: {
              description: 'Email already in use',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
            422: {
              description: 'Validation failed',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
          },
        },
      },
      '/auth/login': {
        post: {
          tags: ['Auth'],
          summary: 'Login',
          description: 'Authenticates an existing user and returns a JWT token.',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: { $ref: '#/components/schemas/LoginRequest' },
              },
            },
          },
          responses: {
            200: {
              description: 'Logged in successfully',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/AuthResponse' },
                },
              },
            },
            401: {
              description: 'Invalid email or password',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
            422: {
              description: 'Validation failed',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
          },
        },
      },
      '/auth/me': {
        get: {
          tags: ['Auth'],
          summary: 'Get current user',
          description: 'Returns the profile of the currently authenticated user.',
          security: [{ BearerAuth: [] }],
          responses: {
            200: {
              description: 'User fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: { $ref: '#/components/schemas/User' },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: {
              description: 'Not authorized',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
          },
        },
      },
      '/employees/me/profile': {
        get: {
          tags: ['Employee Profile'],
          summary: 'Get my profile',
          description:
            'Returns the employee profile of the logged-in user. Auto-creates an empty profile if one does not exist yet.',
          security: [{ BearerAuth: [] }],
          responses: {
            200: {
              description: 'Profile fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: { $ref: '#/components/schemas/EmployeeProfile' },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: {
              description: 'Not authorized — missing or invalid token',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
            403: {
              description: 'Forbidden — employee role required',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
          },
        },
        put: {
          tags: ['Employee Profile'],
          summary: 'Update my profile',
          description:
            'Updates the employee profile. All fields are optional. `isProfileCompleted` is automatically recalculated — it becomes `true` when headline, bio, location, and at least one skill are all filled.',
          security: [{ BearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: { $ref: '#/components/schemas/EmployeeProfileUpdateRequest' },
              },
            },
          },
          responses: {
            200: {
              description: 'Profile updated successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: { $ref: '#/components/schemas/EmployeeProfile' },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: {
              description: 'Not authorized',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
            403: {
              description: 'Forbidden — employee role required',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
            422: {
              description: 'Validation failed',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/ErrorResponse' },
                },
              },
            },
          },
        },
      },
      '/feed/videos': {
        get: {
          tags: ['Feed'],
          summary: 'Get public video feed',
          description: 'Returns public active videos from all employees. Supports pagination, sorting, text search, skill filter, and location filter. Max 50 items per page.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 }, description: 'Page number' },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 10 }, description: 'Items per page (max 50)' },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' }, description: 'Sort field. Prefix `-` for descending. E.g. `-createdAt`, `title`, `-duration`' },
            { name: 'search', in: 'query', schema: { type: 'string' }, description: 'Case-insensitive search across title, description, and skills' },
            { name: 'skill', in: 'query', schema: { type: 'string' }, description: 'Filter by skill (case-insensitive partial match). E.g. `Flutter`' },
            { name: 'location', in: 'query', schema: { type: 'string' }, description: 'Filter by owner location (case-insensitive partial match). E.g. `Istanbul`' },
          ],
          responses: {
            200: {
              description: 'Feed videos fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: {
                            type: 'object',
                            properties: {
                              items: { type: 'array', items: { $ref: '#/components/schemas/Video' } },
                              pagination: { $ref: '#/components/schemas/Pagination' },
                            },
                          },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/videos': {
        post: {
          tags: ['Videos'],
          summary: 'Upload a video',
          description: 'Upload a video file to Cloudinary and create a video document. Use `multipart/form-data`. Field name for the file must be `video`.',
          security: [{ BearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'multipart/form-data': {
                schema: {
                  type: 'object',
                  required: ['video', 'title'],
                  properties: {
                    video: { type: 'string', format: 'binary', description: 'Video file (MP4, MOV, WebM — max 100MB)' },
                    title: { type: 'string', example: 'My Flutter Developer Intro' },
                    description: { type: 'string', example: 'A short intro about my background.' },
                    skills: { type: 'string', example: '["Flutter","Dart","Node.js"]', description: 'JSON array string or comma-separated list' },
                    visibility: { type: 'string', enum: ['public', 'private'], example: 'public' },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: 'Video uploaded successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Video' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — employee role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed or no file provided', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/videos/me': {
        get: {
          tags: ['Videos'],
          summary: 'Get my videos (paginated)',
          description: 'Returns all videos owned by the logged-in employee. Supports pagination, sorting, status filtering, and text search. Max 50 items per page.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 }, description: 'Page number' },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 10 }, description: 'Items per page (max 50)' },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' }, description: 'Sort field. Prefix with `-` for descending. E.g. `-createdAt`, `title`, `-duration`' },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['active', 'archived'], default: 'active' }, description: 'Filter by video status' },
            { name: 'search', in: 'query', schema: { type: 'string' }, description: 'Case-insensitive search across title and description' },
          ],
          responses: {
            200: {
              description: 'Videos fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: {
                            type: 'object',
                            properties: {
                              items: { type: 'array', items: { $ref: '#/components/schemas/Video' } },
                              pagination: { $ref: '#/components/schemas/Pagination' },
                            },
                          },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/videos/{id}': {
        get: {
          tags: ['Videos'],
          summary: 'Get video by ID',
          description: 'Returns a single video document with owner info populated.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Video MongoDB ObjectId' }],
          responses: {
            200: {
              description: 'Video fetched successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Video' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Video not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        delete: {
          tags: ['Videos'],
          summary: 'Delete a video',
          description: 'Deletes the video from Cloudinary and MongoDB. Only the video owner can delete.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Video MongoDB ObjectId' }],
          responses: {
            200: { description: 'Video deleted successfully', content: { 'application/json': { schema: { $ref: '#/components/schemas/ApiResponse' } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — not the video owner', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Video not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/jobs': {
        get: {
          tags: ['Jobs'],
          summary: 'Browse open jobs (paginated)',
          description: 'Returns all open jobs. Supports pagination, sorting, text search, skill, location, and type filters.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 }, description: 'Page number' },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 10 }, description: 'Items per page (max 50)' },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' }, description: 'Sort field. Prefix `-` for descending. E.g. `-createdAt`, `title`' },
            { name: 'search', in: 'query', schema: { type: 'string' }, description: 'Case-insensitive search across title, description, companyName, and skills' },
            { name: 'skill', in: 'query', schema: { type: 'string' }, description: 'Filter by skill (partial match). E.g. `Flutter`' },
            { name: 'location', in: 'query', schema: { type: 'string' }, description: 'Filter by location (partial match). E.g. `Istanbul`' },
            { name: 'type', in: 'query', schema: { type: 'string', enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'] }, description: 'Filter by job type' },
          ],
          responses: {
            200: {
              description: 'Jobs fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Job' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/jobs/dev-seed': {
        post: {
          tags: ['Jobs'],
          summary: '[DEV ONLY] Seed 5 sample jobs',
          description: 'Deletes all existing jobs and inserts 5 sample jobs. Only works when `NODE_ENV !== production`. Blocked in production with 403.',
          security: [{ BearerAuth: [] }],
          responses: {
            201: { description: 'Jobs seeded successfully', content: { 'application/json': { schema: { $ref: '#/components/schemas/ApiResponse' } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden in production', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/jobs/{id}': {
        get: {
          tags: ['Jobs'],
          summary: 'Get job by ID',
          description: 'Returns a single open job by its MongoDB ObjectId.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Job MongoDB ObjectId' }],
          responses: {
            200: {
              description: 'Job fetched successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Job' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/applications': {
        post: {
          tags: ['Applications'],
          summary: 'Submit a job application',
          description: 'Apply to an open job using one of your uploaded videos. One application per employee per job.',
          security: [{ BearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['jobId', 'videoId'],
                  properties: {
                    jobId: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d', description: 'ID of the open job to apply to' },
                    videoId: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0e', description: 'ID of your video — must be owned by you' },
                    coverMessage: { type: 'string', maxLength: 2000, example: 'I am very excited about this opportunity.', description: 'Optional cover message (max 2000 chars)' },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: 'Application submitted successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Application' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — employee role required, or video not yours', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found / not open, or video not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            409: { description: 'Duplicate — already applied to this job', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/applications/me': {
        get: {
          tags: ['Applications'],
          summary: 'Get my applications (paginated)',
          description: 'Returns all applications submitted by the logged-in employee. Supports pagination and status filtering.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 }, description: 'Page number' },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 10 }, description: 'Items per page (max 50)' },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' }, description: 'Sort field' },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['submitted', 'viewed', 'shortlisted', 'rejected'] }, description: 'Filter by application status' },
          ],
          responses: {
            200: {
              description: 'Applications fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Application' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/applications/{id}': {
        get: {
          tags: ['Applications'],
          summary: 'Get application by ID',
          description: 'Returns a single application. Employee can only view their own.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Application MongoDB ObjectId' }],
          responses: {
            200: {
              description: 'Application fetched successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Application' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — not your application', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Application not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/saved-jobs/me': {
        get: {
          tags: ['Saved Jobs'],
          summary: 'Get my saved jobs (paginated)',
          description: 'Returns all jobs saved by the logged-in employee, newest first.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 }, description: 'Page number' },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 10 }, description: 'Items per page (max 50)' },
          ],
          responses: {
            200: {
              description: 'Saved jobs fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/SavedJob' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/saved-jobs/{jobId}': {
        post: {
          tags: ['Saved Jobs'],
          summary: 'Save a job',
          description: 'Save an open job to the employee\'s saved list. Returns 409 if already saved.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'jobId', in: 'path', required: true, schema: { type: 'string' }, description: 'Job MongoDB ObjectId' }],
          responses: {
            201: {
              description: 'Job saved successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/SavedJob' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found or no longer open', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            409: { description: 'Job already saved', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        delete: {
          tags: ['Saved Jobs'],
          summary: 'Unsave a job',
          description: 'Remove a job from the employee\'s saved list. Returns 404 if not saved.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'jobId', in: 'path', required: true, schema: { type: 'string' }, description: 'Job MongoDB ObjectId' }],
          responses: {
            200: { description: 'Job removed from saved list', content: { 'application/json': { schema: { $ref: '#/components/schemas/ApiResponse' } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Saved job not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/notifications/me': {
        get: {
          tags: ['Notifications'],
          summary: 'Get my notifications (paginated)',
          description: 'Returns all notifications for the logged-in employee, newest first. Filter by isRead.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 50, default: 20 } },
            { name: 'isRead', in: 'query', schema: { type: 'boolean' }, description: 'Filter by read status' },
          ],
          responses: {
            200: {
              description: 'Notifications fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Notification' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/notifications/read-all': {
        patch: {
          tags: ['Notifications'],
          summary: 'Mark all notifications as read',
          description: 'Marks every unread notification for the logged-in employee as read.',
          security: [{ BearerAuth: [] }],
          responses: {
            200: {
              description: 'All notifications marked as read',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { modifiedCount: { type: 'integer', example: 3 } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/notifications/{id}/read': {
        patch: {
          tags: ['Notifications'],
          summary: 'Mark a notification as read',
          description: 'Marks a single notification as read. Recipient-only.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Notification ObjectId' }],
          responses: {
            200: {
              description: 'Notification marked as read',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Notification' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — not your notification', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Notification not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/jobs': {
        post: {
          tags: ['Company Job Management'],
          summary: 'Create a job posting',
          description: 'Creates a new job posting owned by the logged-in company. `createdBy` is set automatically from the token.',
          security: [{ BearerAuth: [] }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CreateJobRequest' } } },
          },
          responses: {
            201: { description: 'Job created successfully', content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Job' } } }] } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        get: {
          tags: ['Company Job Management'],
          summary: 'List own job postings (paginated)',
          description: 'Returns all job postings created by the logged-in company, with optional filters.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 10 } },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' } },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['open', 'closed'] } },
            { name: 'type', in: 'query', schema: { type: 'string', enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'] } },
            { name: 'search', in: 'query', schema: { type: 'string' }, description: 'Search in title, description, skills' },
          ],
          responses: {
            200: {
              description: 'Jobs fetched successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Job' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/jobs/{id}': {
        get: {
          tags: ['Company Job Management'],
          summary: 'Get own job by ID',
          description: 'Returns a single job posting owned by the logged-in company.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            200: { description: 'Job fetched successfully', content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Job' } } }] } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        put: {
          tags: ['Company Job Management'],
          summary: 'Update own job',
          description: 'Updates fields of a job posting owned by the logged-in company. `createdBy` cannot be changed.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/UpdateJobRequest' } } },
          },
          responses: {
            200: { description: 'Job updated successfully', content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/Job' } } }] } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found or not yours', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        delete: {
          tags: ['Company Job Management'],
          summary: 'Delete own job',
          description: 'Permanently deletes a job posting owned by the logged-in company.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            200: { description: 'Job deleted successfully', content: { 'application/json': { schema: { $ref: '#/components/schemas/ApiResponse' } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Job not found or not yours', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/me/profile': {
        get: {
          tags: ['Company Profile'],
          summary: 'Get company profile',
          description: 'Returns the company profile for the logged-in company user. Auto-creates with companyName from fullName if not yet created.',
          security: [{ BearerAuth: [] }],
          responses: {
            200: {
              description: 'Company profile fetched successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/CompanyProfile' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
        put: {
          tags: ['Company Profile'],
          summary: 'Update company profile',
          description: 'Updates one or more company profile fields. `isProfileCompleted` is recalculated automatically when companyName, industry, description, and location are all non-empty.',
          security: [{ BearerAuth: [] }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/UpdateCompanyProfileRequest' } } },
          },
          responses: {
            200: {
              description: 'Company profile updated successfully',
              content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/CompanyProfile' } } }] } } },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/applications': {
        get: {
          tags: ['Company Applicant Review'],
          summary: 'List applications for company jobs (paginated)',
          description: 'Returns all applications submitted to jobs owned by the logged-in company. Populates employee, job, and video details.',
          security: [{ BearerAuth: [] }],
          parameters: [
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 10 } },
            { name: 'sort', in: 'query', schema: { type: 'string', default: '-createdAt' } },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['submitted', 'viewed', 'shortlisted', 'rejected'] }, description: 'Filter by application status' },
            { name: 'jobId', in: 'query', schema: { type: 'string' }, description: 'Filter to a specific job owned by the company' },
          ],
          responses: {
            200: {
              description: 'Applications fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      { type: 'object', properties: { data: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/CompanyApplication' } }, pagination: { $ref: '#/components/schemas/Pagination' } } } } },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/applications/{id}': {
        get: {
          tags: ['Company Applicant Review'],
          summary: 'Get a single application by ID',
          description: 'Returns a fully populated application. Returns 404 if the application does not belong to one of the company\'s jobs.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            200: { description: 'Application fetched successfully', content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/CompanyApplication' } } }] } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Application not found or belongs to another company', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/applications/{id}/status': {
        patch: {
          tags: ['Company Applicant Review'],
          summary: 'Update application status',
          description: 'Changes the status of an application. Allowed values: `viewed`, `shortlisted`, `rejected`. Cannot revert to `submitted`. Triggers an in-app notification to the employee.',
          security: [{ BearerAuth: [] }],
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/UpdateApplicationStatusRequest' } } },
          },
          responses: {
            200: { description: 'Application status updated', content: { 'application/json': { schema: { allOf: [{ $ref: '#/components/schemas/ApiResponse' }, { type: 'object', properties: { data: { $ref: '#/components/schemas/CompanyApplication' } } }] } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            404: { description: 'Application not found or belongs to another company', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            422: { description: 'Validation failed', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/companies/dashboard': {
        get: {
          tags: ['Company Dashboard'],
          summary: 'Get company dashboard stats',
          description: 'Returns a summary of the logged-in company\'s activity: job counts, application counts by status, the 5 most recent applications (fully populated), and the top 5 jobs ranked by application volume.',
          security: [{ BearerAuth: [] }],
          responses: {
            200: {
              description: 'Dashboard fetched successfully',
              content: {
                'application/json': {
                  schema: {
                    allOf: [
                      { $ref: '#/components/schemas/ApiResponse' },
                      {
                        type: 'object',
                        properties: {
                          data: {
                            type: 'object',
                            properties: {
                              totalJobs: { type: 'integer', example: 4 },
                              openJobs: { type: 'integer', example: 3 },
                              closedJobs: { type: 'integer', example: 1 },
                              totalApplications: { type: 'integer', example: 12 },
                              submittedApplications: { type: 'integer', example: 5 },
                              viewedApplications: { type: 'integer', example: 3 },
                              shortlistedApplications: { type: 'integer', example: 2 },
                              rejectedApplications: { type: 'integer', example: 2 },
                              recentApplications: {
                                type: 'array',
                                maxItems: 5,
                                items: { $ref: '#/components/schemas/CompanyApplication' },
                              },
                              topJobs: {
                                type: 'array',
                                maxItems: 5,
                                items: {
                                  type: 'object',
                                  properties: {
                                    jobId: { type: 'string', example: '664f1a2b3c4d5e6f7a8b9c0d' },
                                    title: { type: 'string', example: 'Flutter Developer' },
                                    status: { type: 'string', enum: ['open', 'closed'], example: 'open' },
                                    applicationsCount: { type: 'integer', example: 10 },
                                  },
                                },
                              },
                            },
                          },
                        },
                      },
                    ],
                  },
                },
              },
            },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Forbidden — company role required', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
      '/notifications/dev-seed': {
        post: {
          tags: ['Notifications'],
          summary: 'Seed sample notifications (dev only)',
          description: 'Creates 3 sample notifications for the logged-in employee. Blocked in production.',
          security: [{ BearerAuth: [] }],
          responses: {
            201: { description: '3 notifications seeded', content: { 'application/json': { schema: { $ref: '#/components/schemas/ApiResponse' } } } },
            401: { description: 'Not authorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
            403: { description: 'Disabled in production', content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } } },
          },
        },
      },
    },
  },
  apis: [],
};

const swaggerSpec = swaggerJsdoc(options);

module.exports = swaggerSpec;
