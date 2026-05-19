/**
 * ApiQuery — chainable Mongoose query builder.
 *
 * Usage:
 *   const aq = new ApiQuery(Model.find(), req.query)
 *     .filter(['status', 'visibility'])
 *     .search(['title', 'description'])
 *     .sort()
 *     .paginate(pagination);
 *
 *   const items = await aq.exec();
 */

const RESERVED = ['page', 'limit', 'sort', 'search'];

class ApiQuery {
  constructor(mongooseQuery, reqQuery) {
    this.query = mongooseQuery;
    this.reqQuery = reqQuery;
  }

  /**
   * Apply exact-match filters for whitelisted fields only.
   * @param {string[]} allowedFields - list of field names that may be filtered
   */
  filter(allowedFields = []) {
    const filterObj = {};
    allowedFields.forEach((field) => {
      if (this.reqQuery[field] !== undefined) {
        filterObj[field] = this.reqQuery[field];
      }
    });
    if (Object.keys(filterObj).length) {
      this.query = this.query.find(filterObj);
    }
    return this;
  }

  /**
   * Case-insensitive regex search across the given fields.
   * Activated by ?search=<term>
   * @param {string[]} fields - field names to search within
   */
  search(fields = []) {
    const term = this.reqQuery.search;
    if (term && fields.length) {
      const regex = new RegExp(term.trim(), 'i');
      this.query = this.query.find({ $or: fields.map((f) => ({ [f]: regex })) });
    }
    return this;
  }

  /**
   * Apply sorting from ?sort=field or ?sort=-field (comma-separated).
   * @param {string} defaultSort - fallback sort string
   */
  sort(defaultSort = '-createdAt') {
    const sortStr = (this.reqQuery.sort || defaultSort).split(',').join(' ');
    this.query = this.query.sort(sortStr);
    return this;
  }

  /**
   * Apply skip + limit from a parsePagination() result.
   * @param {{ skip: number, limit: number }} pagination
   */
  paginate({ skip, limit }) {
    this.query = this.query.skip(skip).limit(limit);
    return this;
  }

  /** Execute and return the array of documents. */
  exec() {
    return this.query.exec();
  }
}

module.exports = ApiQuery;
