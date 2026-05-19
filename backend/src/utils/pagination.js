const MAX_LIMIT = 50;
const DEFAULT_LIMIT = 10;
const DEFAULT_SORT = '-createdAt';

/**
 * Parse pagination parameters from req.query.
 *
 * @param {object} query - req.query
 * @param {object} defaults - { limit, sort } overrides
 * @returns {{ page, limit, skip, sort, buildMeta }}
 *
 * buildMeta(totalItems) returns the pagination metadata block:
 *   { page, limit, totalItems, totalPages, hasNextPage, hasPrevPage }
 */
const parsePagination = (query = {}, defaults = {}) => {
  const page = Math.max(1, parseInt(query.page, 10) || 1);
  const rawLimit = parseInt(query.limit, 10) || defaults.limit || DEFAULT_LIMIT;
  const limit = Math.min(rawLimit, MAX_LIMIT);
  const skip = (page - 1) * limit;
  const sort = query.sort || defaults.sort || DEFAULT_SORT;

  const buildMeta = (totalItems) => {
    const totalPages = Math.ceil(totalItems / limit) || 1;
    return {
      page,
      limit,
      totalItems,
      totalPages,
      hasNextPage: page < totalPages,
      hasPrevPage: page > 1,
    };
  };

  return { page, limit, skip, sort, buildMeta };
};

module.exports = { parsePagination, MAX_LIMIT, DEFAULT_LIMIT };
