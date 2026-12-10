import { getProfile, updateProfile } from "./profile.service.js";

export async function getProfileController(req, res) {
  const profile = await getProfile({
    userId: req.user.id,
  });

  return res.status(200).json({
    success: true,
    message: "Profile retrieved successfully",
    data: profile,
  });
}

export async function updateProfileController(req, res) {
  const { fullName, phone } = req.body;

  const profile = await updateProfile({
    userId: req.user.id,
    fullName,
    phone,
  });

  return res.status(200).json({
    success: true,
    message: "Profile updated successfully",
    data: profile,
  });
}
