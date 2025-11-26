import express from 'express'
import cors from 'cors'
import 'dotenv/config'
import connectDB from './config/mongodb.js'
import connectCloudinary from './config/cloudinary.js'
import adminRouter from './routes/adminRoute.js'
import doctorRouter from './routes/doctorRoute.js'
import userRouter from './routes/userRoute.js'

// app config
const app = express()
const port = process.env.PORT || 4000

// initialize services (do not crash the process on DB failure; retry logic is in connectDB)
const init = async () => {
  const dbConnected = await connectDB({ retries: 5, initialDelayMs: 1000 })
  if (!dbConnected) {
    console.warn('Proceeding without MongoDB connection. Some API routes will fail until DB is available.')
  }
  await connectCloudinary()
}

init().catch((err) => {
  console.error('Error during initialization:', err)
})

// middlewares
app.use(express.json())
app.use(cors())

// api end point
app.use('/api/admin', adminRouter)
app.use('/api/doctor', doctorRouter)
app.use('/api/user', userRouter)


app.get('/', (req, res) => {
  res.send('Api working...')
})

app.listen(port, () => console.log('Server started', port)) 