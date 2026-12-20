const test = require('node:test')
const assert = require('node:assert/strict')
const {execute,RoomError}=require('./match.cjs')

function memory() {
  const rows = new Map()
  return {
    get: async id=>rows.get(id),
    list: async ()=>[...rows.values()],
    save: async (id,prev,state)=>{
      if((rows.get(id)??null)!==prev)return false
      if(state)rows.set(id,JSON.stringify(state))
      else rows.delete(id)
      return true
    }
  }
}
test('Join with a code, reserve colors and validate game actions on the server',async()=>{
  const store=memory()
  const send=data=>execute(store,data)
  const host=await send({op:'host',name:'Mr X',color:3})
  const {id,token}=host
  assert.deepEqual(await send({op:'list'}),{[id]:{name:'Mr X',locked:true,taken:[3]}})
  const join={op:'join',name:'Nobbie',color:1,id}
  await assert.rejects(send(join),RoomError)
  const guest=await send({...join,pin:host.code})
  assert.equal(guest.code,undefined)
  assert.deepEqual(guest.names,['Mr X','Nobbie'])
  await assert.rejects(send({op:'start',id,token:guest.token}),RoomError)
  await send({op:'lock',id,token,locked:false})
  await assert.rejects(send({...join,color:3}),RoomError)
  const start=await send({op:'start',id,token})
  assert.deepEqual(start.frames[0].colors,[3,1])
  assert.deepEqual(await send({op:'list'}),{})
  const roll={op:'play',id,token,action:-1,version:0}
  await assert.rejects(send({...roll,token:guest.token}),RoomError)
  const first=await send(roll)
  assert.ok(first.frames[1].last>=1 && first.frames[1].last<=6)
  await assert.rejects(send(roll),RoomError)
  const sync=await send({id,token:guest.token,op:'poll',since:0})
  assert.deepEqual(sync.frames[0],first.frames[1])
  await send({op:'leave',id,token})
  await assert.rejects(send({op:'poll',id,token:guest.token}),RoomError)
})
test('Two simultaneous guests cannot reserve the same seat',async()=>{
  const store=memory()
  const {id,token}=await execute(store,{op:'host',name:'Sam',color:1})
  await execute(store,{op:'lock',id,token,locked:false})
  const results=await Promise.allSettled(['A','B'].map(name=>execute(store,{op:'join',id,color:0,name})))
  assert.equal(results.filter(r=>r.status==='fulfilled').length,1)
})
test('An abandoned game expires even when the host stays connected',async()=>{
  const store=memory()
  const {id,token,code}=await execute(store,{op:'host',name:'Sam',color:1},0)
  await execute(store,{op:'join',name:'Joe',color:3,id,pin:code},0)
  await execute(store,{op:'start',id,token},1)
  await execute(store,{op:'poll',id,token},60000)
  await assert.rejects(execute(store,{op:'poll',id,token},120001),RoomError)
})
test('The deployed rules award a bonus roll for finishing a pawn',async()=>{
  const store=memory()
  const {id,token,code}=await execute(store,{op:'host',name:'Sam',color:3})
  await execute(store,{op:'join',name:'Joe',color:0,id,pin:code})
  await execute(store,{op:'start',id,token})
  const initial=await store.get(id)
  const room=JSON.parse(initial)
  room.frames[0].pieces[0]=[53,10,-1,-1]
  room.frames[0].roll=3
  await store.save(id,initial,room)
  const moved=await execute(store,{op:'play',id,token,version:0,action:0})
  assert.equal(moved.frames[1].pieces[0][0],56)
  assert.equal(moved.frames[1].turn,0)
  const rolled=await execute(store,{op:'play',id,token,version:1,action:-1})
  assert.equal(rolled.frames[2].version,2)
})
