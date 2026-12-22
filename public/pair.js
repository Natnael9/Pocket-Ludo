// A single offer/answer exchange per guest. No signaling, STUN or TURN servers.
window.pocketPair = function (host, event) {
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
        padding:12px 17px;border-radius:30px;font:bold 15px system-ui;margin:5px}
      #pocket-pair button.secondary {background:#e2e5ef;color:#192644}
      #pocket-pair textarea {width:94%;font-size:16px;margin-top:10px}
      #pocket-pair canvas,#pocket-pair video {width:100%;height:auto;max-height:49vh;object-fit:contain}
      #pocket-pair summary {padding:10px;cursor:pointer}
    </style>
    <h2>Hotspot pairing</h2>
    <p role="status">Preparing a private invite…</p>
    <canvas hidden></canvas><video hidden muted playsinline></video>
    <button id="scan" hidden></button>
    <details><summary>Use text codes instead</summary>
      <textarea id="outgoing" aria-label="Your code" rows="2" readonly hidden></textarea>
      <button id="copy" hidden>Copy code</button>
      <textarea id="incoming" aria-label="Other player's code" rows="2" placeholder="Paste their code"></textarea>
      <button id="apply">Use code</button>
    </details>
    <button id="cancel" class="secondary">Cancel</button>`
  document.body.append(dialog)
  const get = selector => dialog.querySelector(selector)
  const status = get('p'), video = get('video'), canvas = get('canvas')
  const scan = get('#scan'), input = get('#incoming'), output = get('#outgoing')
  const apply = get('#apply'), copy = get('#copy')
  let pc, channel, timeout, camera, poll, closed = false, busy = false
  dialog.showModal()

  function stopCamera() {
    clearInterval(poll)
    camera?.getTracks().forEach(track => track.stop())
    camera = null
    video.srcObject = null
    video.hidden = true
  }
  function hide() {
    stopCamera()
    clearTimeout(timeout)
    dialog.close()
    dialog.remove()
  }
  function finish(reason) {
    if (closed) return
    closed = true
    hide()
    pc?.close()
    if (reason) event(reason)
  }
  dialog.oncancel = get('#cancel').onclick = () => finish('cancel')
  function failed() {
    if (closed) return
    if (!dialog.isConnected) return finish('close')
    stopCamera()
    clearTimeout(timeout)
    status.textContent = 'Pairing failed. Check that both devices allow local connections on the same Wi-Fi. Cancel and try a fresh invite.'
    canvas.hidden = scan.hidden = get('details').hidden = true
  }
  function bind(dc) {
    if (channel || closed || dc.label !== 'pocket-ludo') return dc.close()
    channel = dc
    dc.onopen = () => {
      if (closed) return
      hide()
      event('open')
    }
    dc.onmessage = ({data}) => {
      if (!closed && typeof data === 'string' && data.startsWith('{') && data.length <= 4096) event(data)
    }
    dc.onclose = dc.onerror = () => finish('close')
  }
  async function showCode(description) {
    await pc.setLocalDescription(description)
    if (pc.iceGatheringState !== 'complete') {
      await new Promise(resolve => {
        const timer = setTimeout(resolve, 4500)
        pc.onicegatheringstatechange = () => {
          if (pc.iceGatheringState === 'complete') {
            clearTimeout(timer)
            resolve()
          }
        }
      })
    }
    if (closed || channel?.readyState === 'open') return
    const sdp = pc.localDescription.sdp
    if (!sdp.includes('a=candidate:')) return failed()
    const code = (host ? 'PL1-offer|' : 'PL1-answer|') + sdp.replace(/\r?\n/g, '|')
    output.value = code
    output.hidden = copy.hidden = false
    scan.hidden = !host
    status.textContent = host
      ? 'Guest taps Join game and scans this invite. Then scan their reply.'
      : 'Show this reply to the host. Keep this screen open until connected.'
    try {
      const qr = PocketQR.create(0, 'L')
      qr.addData(code)
      qr.make()
      const count = qr.getModuleCount()
      canvas.width = canvas.height = (count + 8) * 6
      const draw = canvas.getContext('2d')
      draw.fillStyle = '#fff'
      draw.fillRect(0, 0, canvas.width, canvas.height)
      draw.fillStyle = '#000'
      for (let r = 0; r < count; r++) {
        for (let c = 0; c < count; c++) {
          if (qr.isDark(r, c)) draw.fillRect((c + 4) * 6, (r + 4) * 6, 6, 6)
        }
      }
      canvas.hidden = false
    } catch {
      get('details').open = true
      status.textContent = 'Share the text code with the other player.'
    }
  }
  async function accept(code) {
    if (busy || closed) return
    const type = host ? 'answer' : 'offer'
    const prefix = 'PL1-' + type + '|'
    if (!code.startsWith(prefix) || code.length > 16000) {
      status.textContent = 'Use a Pocket Ludo ' + (host ? 'reply' : 'invite') + ' code.'
      return
    }
    const sdp = code.slice(prefix.length).split('|').join('\r\n')
    if (!sdp.startsWith('v=0\r\n') || !sdp.includes('m=application ') ||
        /\nm=(?!application )/.test(sdp)) {
      status.textContent = 'Invalid game code.'
      return
    }
    busy = true
    stopCamera()
    scan.hidden = input.hidden = apply.hidden = canvas.hidden = true
    status.textContent = 'Connecting over the local network…'
    timeout = setTimeout(failed, 90000)
    try {
      await pc.setRemoteDescription({type, sdp})
      if (!host) await showCode(await pc.createAnswer())
    } catch { failed() }
  }
  apply.onclick = () => accept(input.value.trim())
  copy.onclick = async () => {
    try {
      await navigator.clipboard.writeText(output.value)
      copy.textContent = 'Copied'
    } catch { output.select() }
  }
  scan.textContent = host ? 'Scan reply' : 'Scan invite'
  scan.onclick = async () => {
    scan.hidden = canvas.hidden = true
    status.textContent = 'Point your camera at the other screen.'
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: {facingMode: {ideal: 'environment'}, width: {ideal: 1280}}
      })
      if (closed || busy) return stream.getTracks().forEach(track => track.stop())
      camera = stream
      video.hidden = false
      video.srcObject = camera
      await video.play()
      if (closed || busy) return
      const frame = document.createElement('canvas')
      const ctx = frame.getContext('2d', {willReadFrequently: true})
      poll = setInterval(() => {
        const side = Math.min(video.videoWidth, video.videoHeight)
        if (!side) return
        const size = frame.width = frame.height = Math.min(900, side)
        ctx.drawImage(video, (video.videoWidth-side)/2, (video.videoHeight-side)/2,
          side, side, 0, 0, size, size)
        const code = PocketQR.scan(ctx.getImageData(0,0,size,size).data, size, size,
          {inversionAttempts:'dontInvert'})
        if (code) accept(code.data)
      }, 240)
    } catch {
      stopCamera()
      if (closed || busy) return
      status.textContent = 'Allow camera access or exchange text codes.'
      scan.hidden = false
      canvas.hidden = !host
      get('details').open = true
    }
  }
  // Let Dart retain the returned channel before dispatching any callbacks.
  queueMicrotask(async () => {
    try {
      pc = new RTCPeerConnection({iceServers: []})
      pc.onconnectionstatechange = () => {
        if (pc.connectionState === 'failed') failed()
      }
      if (host) {
        bind(pc.createDataChannel('pocket-ludo'))
        await showCode(await pc.createOffer())
      } else {
        pc.ondatachannel = e => bind(e.channel)
        status.textContent = 'Scan the invite shown on the host’s screen.'
        scan.hidden = false
      }
    } catch { failed() }
  })
  return {
    send(data) {
      if (channel?.readyState === 'open') channel.send(data)
    },
    close() { finish() }
  }
}
