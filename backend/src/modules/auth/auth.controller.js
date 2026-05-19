const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const authService = require('./auth.service');
const { registerSchema, loginSchema } = require('./auth.validator');

const validate = (schema, body, res) => {
  const { error, value } = schema.validate(body, { abortEarly: false });
  if (error) {
    res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
    return { valid: false };
  }
  return { valid: true, value };
};

const register = asyncHandler(async (req, res) => {
  const { valid, value } = validate(registerSchema, req.body, res);
  if (!valid) return;

  const result = await authService.register(value);
  return success(res, result, 'Registered successfully.', 201);
});

const login = asyncHandler(async (req, res) => {
  const { valid, value } = validate(loginSchema, req.body, res);
  if (!valid) return;

  const result = await authService.login(value);
  return success(res, result, 'Logged in successfully.');
});

const getMe = asyncHandler(async (req, res) => {
  const user = await authService.getMe(req.user._id);
  return success(res, user, 'User fetched successfully.');
});

module.exports = { register, login, getMe };
