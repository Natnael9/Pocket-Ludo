// Only follow canonical Pocket Ludo invites from a private local address.
function localInvite(text) {
  const match = /^http:\/\/(\d{1,3}(?:\.\d{1,3}){3}):41862\/#join=(?:open|\d{6})$/.exec(text)
  if (!match) return false
  const parts = match[1].split('.')
  if (parts.some(p => Number(p) > 255 || String(Number(p)) !== p)) return false
  const [first, second] = parts.map(Number)
  return first === 10 || (first === 192 && second === 168) ||
    (first === 172 && second >= 16 && second <= 31)
}

window.scanPocketInvite = async function () {
  if (document.getElementById('pocket-pair')) return
  const dialog = document.createElement('dialog')
  dialog.id = 'pocket-pair'
  dialog.innerHTML = `
    <style>
      #pocket-pair {width:min(380px,88vw);max-height:90vh;overflow:auto;padding:18px;
        box-sizing:border-box;border:0;border-radius:22px;text-align:center;
        background:#f6f5ef;color:#192644;font:16px/1.35 system-ui}
      #pocket-pair::backdrop {background:#101930aa}
      #pocket-pair h2 {margin:0;font-size:23px}
      #pocket-pair p {margin:10px 0}
      #pocket-pair button {border:0;background:#192644;color:white;
        padding:12px 20px;border-radius:30px;font:bold 15px system-ui;margin:5px}
      #pocket-pair video {max-width:100%;max-height:50vh;border-radius:14px}
    </style>
    <h2>Scan to join</h2>
    <p role="status">Point your camera at the QR code in your host’s lobby.</p>
    <video muted playsinline></video>
    <form method="dialog"><button>Cancel</button></form>`
  document.body.append(dialog)
  const video = dialog.querySelector('video')
  const status = dialog.querySelector('p')
  let stream, timer
  function stop() {
    clearInterval(timer)
    stream?.getTracks().forEach(track => track.stop())
    video.srcObject = null
    window.removeEventListener('pagehide', stop)
    dialog.remove()
  }
  dialog.onclose = stop
  window.addEventListener('pagehide', stop)
  dialog.showModal()
  try {
    stream = await navigator.mediaDevices.getUserMedia({
      video: {facingMode: {ideal: 'environment'}, width: {ideal: 1280}}
    })
    if (!dialog.open) return stop()
    video.srcObject = stream
    await video.play()
    if (!dialog.open) return stop()
    const frame = document.createElement('canvas')
    const ctx = frame.getContext('2d', {willReadFrequently: true})
    timer = setInterval(() => {
      const side = Math.min(video.videoWidth, video.videoHeight)
      if (!side) return
      const size = frame.width = frame.height = Math.min(720, side)
      ctx.drawImage(video, (video.videoWidth-side)/2, (video.videoHeight-side)/2,
        side, side, 0, 0, size, size)
      const code = PocketQR.scan(ctx.getImageData(0, 0, size, size).data, size, size,
        {inversionAttempts: 'dontInvert'})
      if (!code) return
      if (!localInvite(code.data)) {
        status.textContent = 'Scan a Pocket Ludo QR code from an Android or PC host.'
        return
      }
      stop()
      location.assign(code.data)
    }, 200)
  } catch {
    stream?.getTracks().forEach(track => track.stop())
    video.hidden = true
    status.textContent = 'Allow camera access, or scan the host’s code with your phone camera.'
  }
}
