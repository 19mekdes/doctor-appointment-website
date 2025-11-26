import {v2 as cloudinary} from 'cloudinary'

const connectCloudinary = async () => {
  const name = process.env.CLOUDINARY_NAME
  const key = process.env.CLOUDINARY_API_KEY
  const secret = process.env.CLOUDINARY_SECRET_KEY

  if (!name || !key || !secret) {
    console.warn('Cloudinary environment variables not fully set. Image uploads may fail. See backend/.env.example')
    return
  }

  cloudinary.config({
    cloud_name: name,
    api_key: key,
    api_secret: secret
  })
  console.log('Cloudinary configured')
}

export default connectCloudinary