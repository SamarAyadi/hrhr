const mongoose = require('mongoose');

const companyProfileSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
    },
    companyName: {
      type: String,
      required: true,
      trim: true,
    },
    industry: { type: String, default: '' },
    description: { type: String, default: '' },
    website: { type: String, default: '' },
    location: { type: String, default: '' },
    size: {
      type: String,
      enum: ['1-10', '11-50', '51-200', '201-500', '500+'],
      default: '1-10',
    },
    logo: { type: String, default: null },
    foundedYear: { type: Number, default: null },
    isProfileCompleted: { type: Boolean, default: false },
  },
  { timestamps: true }
);

companyProfileSchema.index({ user: 1 });

module.exports = mongoose.model('CompanyProfile', companyProfileSchema);
