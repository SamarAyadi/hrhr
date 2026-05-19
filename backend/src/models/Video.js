const mongoose = require('mongoose');

const videoSchema = new mongoose.Schema(
  {
    owner: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    title: {
      type: String,
      required: [true, 'Title is required.'],
      trim: true,
    },
    description: { type: String, default: '' },
    videoUrl: { type: String, required: true },
    cloudinaryPublicId: { type: String, required: true },
    thumbnailUrl: { type: String, default: '' },
    duration: { type: Number, default: 0 },
    skills: { type: [String], default: [] },
    visibility: {
      type: String,
      enum: ['public', 'private'],
      default: 'public',
    },
    status: {
      type: String,
      enum: ['active', 'archived'],
      default: 'active',
    },
    likesCount: { type: Number, default: 0 },
    viewsCount: { type: Number, default: 0 },
  },
  { timestamps: true }
);

videoSchema.index({ owner: 1, createdAt: -1 });
videoSchema.index({ visibility: 1, status: 1, createdAt: -1 });

module.exports = mongoose.model('Video', videoSchema);
