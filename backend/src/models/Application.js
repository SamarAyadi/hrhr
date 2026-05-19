const mongoose = require('mongoose');

const applicationSchema = new mongoose.Schema(
  {
    employee: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    job: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Job',
      required: true,
    },
    video: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Video',
      required: true,
    },
    coverMessage: { type: String, default: '' },
    status: {
      type: String,
      enum: ['submitted', 'viewed', 'shortlisted', 'rejected'],
      default: 'submitted',
    },
  },
  { timestamps: true }
);

// One application per employee per job
applicationSchema.index({ employee: 1, job: 1 }, { unique: true });

module.exports = mongoose.model('Application', applicationSchema);
