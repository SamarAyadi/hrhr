const mongoose = require('mongoose');

const jobSchema = new mongoose.Schema(
  {
    title: { type: String, required: [true, 'Job title is required.'], trim: true },
    description: { type: String, required: [true, 'Job description is required.'] },
    companyName: { type: String, required: [true, 'Company name is required.'], trim: true },
    location: { type: String, default: '' },
    type: {
      type: String,
      enum: ['full-time', 'part-time', 'internship', 'freelance', 'contract'],
      default: 'full-time',
    },
    skills: { type: [String], default: [] },
    salaryMin: { type: Number, default: null },
    salaryMax: { type: Number, default: null },
    currency: { type: String, default: 'USD' },
    status: { type: String, enum: ['open', 'closed'], default: 'open' },
    createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
  },
  { timestamps: true }
);

jobSchema.index({ status: 1, createdAt: -1 });
jobSchema.index({ status: 1, type: 1 });
jobSchema.index({ status: 1, skills: 1 });

module.exports = mongoose.model('Job', jobSchema);
