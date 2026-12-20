const store = require('../server/store.cjs')
const {execute, RoomError} = require('../server/match.cjs')

module.exports = async (req,res) => {
  res.setHeader('Cache-Control','no-store')
  if (req.method !== 'POST' || !req.headers['content-type']?.startsWith('application/json')) {
    return res.status(405).end()
  }
  try {
    const request = req.body
    if (!request || JSON.stringify(request).length > 1500) return res.status(400).end()
    return res.status(200).json(await execute(store,request))
  } catch (error) {
    return res.status(error instanceof RoomError ? 409 : 503).json({error:'Room unavailable'})
  }
}
