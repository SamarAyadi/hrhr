const mongoose = require('mongoose');

const employeeProfileSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
    },
    headline: { type: String, default: '' },
    bio: { type: String, default: '' },
    skills: { type: [String], default: [] },
    location: { type: String, default: '' },
    experienceLevel: {
      type: String,
      enum: ['student', 'junior', 'mid', 'senior'],
      default: 'student',
    },
    education: { type: String, default: '' },
    experience: { type: String, default: '' },
    portfolioUrl: { type: String, default: '' },
    linkedinUrl: { type: String, default: '' },
    githubUrl: { type: String, default: '' },
    phone: { type: String, default: '' },
    isProfileCompleted: { type: Boolean, default: false },
  },
  { timestamps: true }
);

module.exports = mongoose.model('EmployeeProfile', employeeProfileSchema);
