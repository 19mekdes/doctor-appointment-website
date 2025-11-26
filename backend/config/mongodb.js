import mongoose from "mongoose";

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

/**
 * Try to connect to MongoDB with retries. Returns true if connected, false otherwise.
 * The caller should decide whether to continue running if the DB is not available.
 */
const connectDB = async (options = { retries: 5, initialDelayMs: 1000 }) => {
  const baseUri = process.env.MONGODB_URI
  if (!baseUri) {
    console.error('MONGODB_URI is not set. Please create a .env file with MONGODB_URI. See backend/.env.example')
    return false
  }

  const fullUri = `${baseUri}/prescripto`
  mongoose.connection.on('connected', () => console.log('Database Connected'))

  let attempt = 0
  let delay = options.initialDelayMs || 1000
  while (attempt < (options.retries || 5)) {
    try {
      attempt += 1
      console.log(`Attempting to connect to MongoDB (attempt ${attempt})...`)
      await mongoose.connect(fullUri)
      console.log('Connected to MongoDB')
      return true
    } catch (err) {
      console.warn(`MongoDB connection attempt ${attempt} failed: ${err.message}`)
      if (attempt >= (options.retries || 5)) {
        console.error('Exceeded MongoDB connection attempts. Proceeding without DB. Some features may fail.')
        return false
      }
      await sleep(delay)
      delay *= 2 // exponential backoff
    }
  }
  return false
}

export default connectDB