(function dartProgram(){function copyProperties(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
b[r]=a[r]}}function mixinPropertiesHard(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
if(!b.hasOwnProperty(r)){b[r]=a[r]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var t=function(){}
t.prototype={p:{}}
var s=new t()
if(!(Object.getPrototypeOf(s)&&Object.getPrototypeOf(s).p===t.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var r=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(r))return true}}catch(q){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var t=Object.create(b.prototype)
copyProperties(a.prototype,t)
a.prototype=t}}function inheritMany(a,b){for(var t=0;t<b.length;t++){inherit(b[t],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){var s=d()
if(a[b]!==t){A.eV(b)}a[b]=s}var r=a[b]
a[c]=function(){return r}
return r}}function makeConstList(a,b){if(b!=null)A.A(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var t=0;t<a.length;++t){convertToFastObject(a[t])}}var y=0
function instanceTearOffGetter(a,b){var t=null
return a?function(c){if(t===null)t=A.bZ(b)
return new t(c,this)}:function(){if(t===null)t=A.bZ(b)
return new t(this,null)}}function staticTearOffGetter(a){var t=null
return function(){if(t===null)t=A.bZ(a).prototype
return t}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var t=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var s=staticTearOffGetter(t)
a[b]=s}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var t=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var s=instanceTearOffGetter(c,t)
a[b]=s}function setOrUpdateInterceptorsByTag(a){var t=v.interceptorsByTag
if(!t){v.interceptorsByTag=a
return}copyProperties(a,t)}function setOrUpdateLeafTags(a){var t=v.leafTags
if(!t){v.leafTags=a
return}copyProperties(a,t)}function updateTypes(a){var t=v.types
var s=t.length
t.push.apply(t,a)
return s}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var t=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},s=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:t(0,0,null,["$0"],0),_instance_1u:t(0,1,null,["$1"],0),_instance_2u:t(0,2,null,["$2"],0),_instance_0i:t(1,0,null,["$0"],0),_instance_1i:t(1,1,null,["$1"],0),_instance_2i:t(1,2,null,["$2"],0),_static_0:s(0,null,["$0"],0),_static_1:s(1,null,["$1"],0),_static_2:s(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
c3(a,b,c,d){return{i:a,p:b,e:c,x:d}},
bI(a){var t,s,r,q,p,o=a[v.dispatchPropertyName]
if(o==null)if($.c1==null){A.eL()
o=a[v.dispatchPropertyName]}if(o!=null){t=o.p
if(!1===t)return o.i
if(!0===t)return a
s=Object.getPrototypeOf(a)
if(t===s)return o.i
if(o.e===s)throw A.d(A.cp("Return interceptor for "+A.n(t(a,o))))}r=a.constructor
if(r==null)q=null
else{p=$.bv
if(p==null)p=$.bv=v.getIsolateTag("_$dart_js")
q=r[p]}if(q!=null)return q
q=A.eQ(a)
if(q!=null)return q
if(typeof a=="function")return B.t
t=Object.getPrototypeOf(a)
if(t==null)return B.j
if(t===Object.prototype)return B.j
if(typeof r=="function"){p=$.bv
if(p==null)p=$.bv=v.getIsolateTag("_$dart_js")
Object.defineProperty(r,p,{value:B.f,enumerable:false,writable:true,configurable:true})
return B.f}return B.f},
du(a,b){if(a>4294967295)throw A.d(A.b5(a,0,4294967295,"length",null))
return J.dv(new Array(a),b)},
dt(a,b){return A.A(new Array(a),b.j("p<0>"))},
dv(a,b){var t=A.A(a,b.j("p<0>"))
t.$flags=1
return t},
T(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.ab.prototype
return J.aO.prototype}if(typeof a=="string")return J.a0.prototype
if(a==null)return J.ac.prototype
if(typeof a=="boolean")return J.aN.prototype
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.D.prototype
if(typeof a=="symbol")return J.a2.prototype
if(typeof a=="bigint")return J.a1.prototype
return a}if(a instanceof A.l)return a
return J.bI(a)},
bH(a){if(typeof a=="string")return J.a0.prototype
if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.D.prototype
if(typeof a=="symbol")return J.a2.prototype
if(typeof a=="bigint")return J.a1.prototype
return a}if(a instanceof A.l)return a
return J.bI(a)},
cO(a){if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.D.prototype
if(typeof a=="symbol")return J.a2.prototype
if(typeof a=="bigint")return J.a1.prototype
return a}if(a instanceof A.l)return a
return J.bI(a)},
eH(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.D.prototype
if(typeof a=="symbol")return J.a2.prototype
if(typeof a=="bigint")return J.a1.prototype
return a}if(a instanceof A.l)return a
return J.bI(a)},
d9(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.T(a).D(a,b)},
da(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.eO(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.bH(a).i(a,b)},
db(a,b,c){return J.eH(a).V(a,b,c)},
bh(a){return J.T(a).gq(a)},
dc(a){return J.cO(a).gY(a)},
bQ(a){return J.cO(a).gt(a)},
c5(a){return J.bH(a).gk(a)},
dd(a){return J.T(a).gl(a)},
aC(a){return J.T(a).h(a)},
aL:function aL(){},
aN:function aN(){},
ac:function ac(){},
ae:function ae(){},
G:function G(){},
b2:function b2(){},
ar:function ar(){},
D:function D(){},
a1:function a1(){},
a2:function a2(){},
p:function p(a){this.$ti=a},
aM:function aM(){},
bm:function bm(a){this.$ti=a},
X:function X(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
ad:function ad(){},
ab:function ab(){},
aO:function aO(){},
a0:function a0(){}},A={bR:function bR(){},
c2(a){var t,s
for(t=$.y.length,s=0;s<t;++s)if(a===$.y[s])return!0
return!1},
aR:function aR(a){this.a=a},
aa:function aa(){},
M:function M(){},
a3:function a3(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
u:function u(){},
cV(a){var t=v.mangledGlobalNames[a]
if(t!=null)return t
return"minified:"+a},
eO(a,b){var t
if(b!=null){t=b.x
if(t!=null)return t}return u.p.b(a)},
n(a){var t
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
t=J.aC(a)
return t},
b3(a){var t,s=$.cl
if(s==null)s=$.cl=Symbol("identityHashCode")
t=a[s]
if(t==null){t=Math.random()*0x3fffffff|0
a[s]=t}return t},
b4(a){var t,s,r,q
if(a instanceof A.l)return A.x(A.aB(a),null)
t=J.T(a)
if(t===B.q||t===B.u||u.o.b(a)){s=B.h(a)
if(s!=="Object"&&s!=="")return s
r=a.constructor
if(typeof r=="function"){q=r.name
if(typeof q=="string"&&q!=="Object"&&q!=="")return q}}return A.x(A.aB(a),null)},
dy(a){var t,s,r
if(typeof a=="number"||A.bY(a))return J.aC(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.F)return a.h(0)
t=$.d8()
for(s=0;s<1;++s){r=t[s].ag(a)
if(r!=null)return r}return"Instance of '"+A.b4(a)+"'"},
r(a){var t
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){t=a-65536
return String.fromCharCode((B.c.U(t,10)|55296)>>>0,t&1023|56320)}throw A.d(A.b5(a,0,1114111,null,null))},
b(a,b){if(a==null)J.c5(a)
throw A.d(A.bg(a,b))},
bg(a,b){var t,s="index"
if(!A.cI(b))return new A.K(!0,b,s,null)
t=J.c5(a)
if(b<0||b>=t)return A.cf(b,t,a,s)
return new A.a5(null,null,!0,b,s,"Value not in range")},
d(a){return A.t(a,new Error())},
t(a,b){var t
if(a==null)a=new A.aq()
b.dartException=a
t=A.eW
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:t})
b.name=""}else b.toString=t
return b},
eW(){return J.aC(this.dartException)},
bO(a,b){throw A.t(a,b==null?new Error():b)},
bP(a,b,c){var t
if(b==null)b=0
if(c==null)c=0
t=Error()
A.bO(A.eb(a,b,c),t)},
eb(a,b,c){var t,s,r,q,p,o,n,m,l
if(typeof b=="string")t=b
else{s="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
r=s.length
q=b
if(q>r){c=q/r|0
q%=r}t=s[q]}p=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
o=u.j.b(a)?"list":"ByteData"
n=a.$flags|0
m="a "
if((n&4)!==0)l="constant "
else if((n&2)!==0){l="unmodifiable "
m="an "}else l=(n&1)!==0?"fixed-length ":""
return new A.as("'"+t+"': Cannot "+p+" "+m+l+o)},
cU(a){throw A.d(A.Z(a))},
E(a){var t,s,r,q,p,o
a=A.eU(a.replace(String({}),"$receiver$"))
t=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(t==null)t=A.A([],u.s)
s=t.indexOf("\\$arguments\\$")
r=t.indexOf("\\$argumentsExpr\\$")
q=t.indexOf("\\$expr\\$")
p=t.indexOf("\\$method\\$")
o=t.indexOf("\\$receiver\\$")
return new A.bt(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),s,r,q,p,o)},
bu(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(t){return t.message}}(a)},
co(a){return function($expr$){try{$expr$.$method$}catch(t){return t.message}}(a)},
bS(a,b){var t=b==null,s=t?null:b.method
return new A.aP(a,s,t?null:b.receiver)},
cW(a){if(a==null)return new A.bs(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.W(a,a.dartException)
return A.eC(a)},
W(a,b){if(u.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
eC(a){var t,s,r,q,p,o,n,m,l,k,j,i,h
if(!("message" in a))return a
t=a.message
if("number" in a&&typeof a.number=="number"){s=a.number
r=s&65535
if((B.c.U(s,16)&8191)===10)switch(r){case 438:return A.W(a,A.bS(A.n(t)+" (Error "+r+")",null))
case 445:case 5007:A.n(t)
return A.W(a,new A.an())}}if(a instanceof TypeError){q=$.cZ()
p=$.d_()
o=$.d0()
n=$.d1()
m=$.d4()
l=$.d5()
k=$.d3()
$.d2()
j=$.d7()
i=$.d6()
h=q.u(t)
if(h!=null)return A.W(a,A.bS(A.J(t),h))
else{h=p.u(t)
if(h!=null){h.method="call"
return A.W(a,A.bS(A.J(t),h))}else if(o.u(t)!=null||n.u(t)!=null||m.u(t)!=null||l.u(t)!=null||k.u(t)!=null||n.u(t)!=null||j.u(t)!=null||i.u(t)!=null){A.J(t)
return A.W(a,new A.an())}}return A.W(a,new A.ba(typeof t=="string"?t:""))}if(a instanceof RangeError){if(typeof t=="string"&&t.indexOf("call stack")!==-1)return new A.ap()
t=function(b){try{return String(b)}catch(g){}return null}(a)
return A.W(a,new A.K(!1,null,null,typeof t=="string"?t.replace(/^RangeError:\s*/,""):t))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof t=="string"&&t==="too much recursion")return new A.ap()
return a},
eT(a){if(a==null)return J.bh(a)
if(typeof a=="object")return A.b3(a)
return J.bh(a)},
eG(a,b){var t,s,r,q=a.length
for(t=0;t<q;t=r){s=t+1
r=s+1
b.v(0,a[t],a[s])}return b},
dk(a1){var t,s,r,q,p,o,n,m,l,k,j=a1.co,i=a1.iS,h=a1.iI,g=a1.nDA,f=a1.aI,e=a1.fs,d=a1.cs,c=e[0],b=d[0],a=j[c],a0=a1.fT
a0.toString
t=i?Object.create(new A.b7().constructor.prototype):Object.create(new A.Y(null,null).constructor.prototype)
t.$initialize=t.constructor
s=i?function static_tear_off(){this.$initialize()}:function tear_off(a2,a3){this.$initialize(a2,a3)}
t.constructor=s
s.prototype=t
t.$_name=c
t.$_target=a
r=!i
if(r)q=A.cc(c,a,h,g)
else{t.$static_name=c
q=a}t.$S=A.dg(a0,i,h)
t[b]=q
for(p=q,o=1;o<e.length;++o){n=e[o]
if(typeof n=="string"){m=j[n]
l=n
n=m}else l=""
k=d[o]
if(k!=null){if(r)n=A.cc(l,n,h,g)
t[k]=n}if(o===f)p=n}t.$C=p
t.$R=a1.rC
t.$D=a1.dV
return s},
dg(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.d("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.de)}throw A.d("Error in functionType of tearoff")},
dh(a,b,c,d){var t=A.ca
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,t)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,t)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,t)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,t)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,t)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,t)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,t)}},
cc(a,b,c,d){if(c)return A.dj(a,b,d)
return A.dh(b.length,d,a,b)},
di(a,b,c,d){var t=A.ca,s=A.df
switch(b?-1:a){case 0:throw A.d(new A.b6("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,s,t)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,s,t)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,s,t)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,s,t)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,s,t)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,s,t)
default:return function(e,f,g){return function(){var r=[g(this)]
Array.prototype.push.apply(r,arguments)
return e.apply(f(this),r)}}(d,s,t)}},
dj(a,b,c){var t,s
if($.c8==null)$.c8=A.c7("interceptor")
if($.c9==null)$.c9=A.c7("receiver")
t=b.length
s=A.di(t,c,a,b)
return s},
bZ(a){return A.dk(a)},
de(a,b){return A.bB(v.typeUniverse,A.aB(a.a),b)},
ca(a){return a.a},
df(a){return a.b},
c7(a){var t,s,r,q=new A.Y("receiver","interceptor"),p=Object.getOwnPropertyNames(q)
p.$flags=1
t=p
for(p=t.length,s=0;s<p;++s){r=t[s]
if(q[r]===a)return r}throw A.d(A.c6("Field name "+a+" not found."))},
cP(a){return v.getIsolateTag(a)},
fd(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
eQ(a){var t,s,r,q,p,o=A.J($.cQ.$1(a)),n=$.bG[o]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.bM[o]
if(t!=null)return t
s=v.interceptorsByTag[o]
if(s==null){r=A.cE($.cM.$2(a,o))
if(r!=null){n=$.bG[r]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.bM[r]
if(t!=null)return t
s=v.interceptorsByTag[r]
o=r}}if(s==null)return null
t=s.prototype
q=o[0]
if(q==="!"){n=A.bN(t)
$.bG[o]=n
Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}if(q==="~"){$.bM[o]=t
return t}if(q==="-"){p=A.bN(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}if(q==="+")return A.cS(a,t)
if(q==="*")throw A.d(A.cp(o))
if(v.leafTags[o]===true){p=A.bN(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}else return A.cS(a,t)},
cS(a,b){var t=Object.getPrototypeOf(a)
Object.defineProperty(t,v.dispatchPropertyName,{value:J.c3(b,t,null,null),enumerable:false,writable:true,configurable:true})
return b},
bN(a){return J.c3(a,!1,null,!!a.$iw)},
eS(a,b,c){var t=b.prototype
if(v.leafTags[a]===true)return A.bN(t)
else return J.c3(t,c,null,null)},
eL(){if(!0===$.c1)return
$.c1=!0
A.eM()},
eM(){var t,s,r,q,p,o,n,m
$.bG=Object.create(null)
$.bM=Object.create(null)
A.eK()
t=v.interceptorsByTag
s=Object.getOwnPropertyNames(t)
if(typeof window!="undefined"){window
r=function(){}
for(q=0;q<s.length;++q){p=s[q]
o=$.cT.$1(p)
if(o!=null){n=A.eS(p,t[p],o)
if(n!=null){Object.defineProperty(o,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
r.prototype=o}}}}for(q=0;q<s.length;++q){p=s[q]
if(/^[A-Za-z_]/.test(p)){m=t[p]
t["!"+p]=m
t["~"+p]=m
t["-"+p]=m
t["+"+p]=m
t["*"+p]=m}}},
eK(){var t,s,r,q,p,o,n=B.k()
n=A.a8(B.l,A.a8(B.m,A.a8(B.i,A.a8(B.i,A.a8(B.n,A.a8(B.o,A.a8(B.p(B.h),n)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){t=dartNativeDispatchHooksTransformer
if(typeof t=="function")t=[t]
if(Array.isArray(t))for(s=0;s<t.length;++s){r=t[s]
if(typeof r=="function")n=r(n)||n}}q=n.getTag
p=n.getUnknownTag
o=n.prototypeForTag
$.cQ=new A.bJ(q)
$.cM=new A.bK(p)
$.cT=new A.bL(o)},
a8(a,b){return a(b)||b},
eE(a,b){var t=b.length,s=v.rttc[""+t+";"+a]
if(s==null)return null
if(t===0)return s
if(t===s.length)return s.apply(null,b)
return s(b)},
eU(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
ao:function ao(){},
bt:function bt(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
an:function an(){},
aP:function aP(a,b,c){this.a=a
this.b=b
this.c=c},
ba:function ba(a){this.a=a},
bs:function bs(a){this.a=a},
F:function F(){},
aF:function aF(){},
b8:function b8(){},
b7:function b7(){},
Y:function Y(a,b){this.a=a
this.b=b},
b6:function b6(a){this.a=a},
af:function af(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
bq:function bq(a,b){this.a=a
this.b=b
this.c=null},
L:function L(a,b){this.a=a
this.$ti=b},
aS:function aS(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
bJ:function bJ(a){this.a=a},
bK:function bK(a){this.a=a},
bL:function bL(a){this.a=a},
dx(a,b,c){var t=new Uint8Array(a,b,c)
return t},
P(a,b,c){if(a>>>0!==a||a>=c)throw A.d(A.bg(b,a))},
N:function N(){},
ak:function ak(){},
bC:function bC(a){this.a=a},
ah:function ah(){},
a4:function a4(){},
ai:function ai(){},
aj:function aj(){},
aV:function aV(){},
aW:function aW(){},
aX:function aX(){},
aY:function aY(){},
aZ:function aZ(){},
b_:function b_(){},
b0:function b0(){},
al:function al(){},
b1:function b1(){},
at:function at(){},
au:function au(){},
av:function av(){},
aw:function aw(){},
bU(a,b){var t=b.c
return t==null?b.c=A.az(a,"cd",[b.x]):t},
cm(a){var t=a.w
if(t===6||t===7)return A.cm(a.x)
return t===11||t===12},
dC(a){return a.as},
c0(a){return A.bA(v.typeUniverse,a,!1)},
Q(a0,a1,a2,a3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a1.w
switch(a){case 5:case 1:case 2:case 3:case 4:return a1
case 6:t=a1.x
s=A.Q(a0,t,a2,a3)
if(s===t)return a1
return A.cy(a0,s,!0)
case 7:t=a1.x
s=A.Q(a0,t,a2,a3)
if(s===t)return a1
return A.cx(a0,s,!0)
case 8:r=a1.y
q=A.a7(a0,r,a2,a3)
if(q===r)return a1
return A.az(a0,a1.x,q)
case 9:p=a1.x
o=A.Q(a0,p,a2,a3)
n=a1.y
m=A.a7(a0,n,a2,a3)
if(o===p&&m===n)return a1
return A.bV(a0,o,m)
case 10:l=a1.x
k=a1.y
j=A.a7(a0,k,a2,a3)
if(j===k)return a1
return A.cz(a0,l,j)
case 11:i=a1.x
h=A.Q(a0,i,a2,a3)
g=a1.y
f=A.ez(a0,g,a2,a3)
if(h===i&&f===g)return a1
return A.cw(a0,h,f)
case 12:e=a1.y
a3+=e.length
d=A.a7(a0,e,a2,a3)
p=a1.x
o=A.Q(a0,p,a2,a3)
if(d===e&&o===p)return a1
return A.bW(a0,o,d,!0)
case 13:c=a1.x
if(c<a3)return a1
b=a2[c-a3]
if(b==null)return a1
return b
default:throw A.d(A.aE("Attempted to substitute unexpected RTI kind "+a))}},
a7(a,b,c,d){var t,s,r,q,p=b.length,o=A.bD(p)
for(t=!1,s=0;s<p;++s){r=b[s]
q=A.Q(a,r,c,d)
if(q!==r)t=!0
o[s]=q}return t?o:b},
eA(a,b,c,d){var t,s,r,q,p,o,n=b.length,m=A.bD(n)
for(t=!1,s=0;s<n;s+=3){r=b[s]
q=b[s+1]
p=b[s+2]
o=A.Q(a,p,c,d)
if(o!==p)t=!0
m.splice(s,3,r,q,o)}return t?m:b},
ez(a,b,c,d){var t,s=b.a,r=A.a7(a,s,c,d),q=b.b,p=A.a7(a,q,c,d),o=b.c,n=A.eA(a,o,c,d)
if(r===s&&p===q&&n===o)return b
t=new A.bc()
t.a=r
t.b=p
t.c=n
return t},
A(a,b){a[v.arrayRti]=b
return a},
cN(a){var t=a.$S
if(t!=null){if(typeof t=="number")return A.eJ(t)
return a.$S()}return null},
eN(a,b){var t
if(A.cm(b))if(a instanceof A.F){t=A.cN(a)
if(t!=null)return t}return A.aB(a)},
aB(a){if(a instanceof A.l)return A.bF(a)
if(Array.isArray(a))return A.I(a)
return A.bX(J.T(a))},
I(a){var t=a[v.arrayRti],s=u.b
if(t==null)return s
if(t.constructor!==s.constructor)return s
return t},
bF(a){var t=a.$ti
return t!=null?t:A.bX(a)},
bX(a){var t=a.constructor,s=t.$ccache
if(s!=null)return s
return A.ei(a,t)},
ei(a,b){var t=a instanceof A.F?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,s=A.dZ(v.typeUniverse,t.name)
b.$ccache=s
return s},
eJ(a){var t,s=v.types,r=s[a]
if(typeof r=="string"){t=A.bA(v.typeUniverse,r,!1)
s[a]=t
return t}return r},
eI(a){return A.S(A.bF(a))},
ey(a){var t=a instanceof A.F?A.cN(a):null
if(t!=null)return t
if(u.k.b(a))return J.dd(a).a
if(Array.isArray(a))return A.I(a)
return A.aB(a)},
S(a){var t=a.r
return t==null?a.r=new A.bz(a):t},
C(a){return A.S(A.bA(v.typeUniverse,a,!1))},
eh(a){var t=this
t.b=A.ex(t)
return t.b(a)},
ex(a){var t,s,r,q,p
if(a===u.K)return A.eo
if(A.U(a))return A.es
t=a.w
if(t===6)return A.ef
if(t===1)return A.cK
if(t===7)return A.ej
s=A.ew(a)
if(s!=null)return s
if(t===8){r=a.x
if(a.y.every(A.U)){a.f="$i"+r
if(r==="f")return A.em
if(a===u.m)return A.el
return A.er}}else if(t===10){q=A.eE(a.x,a.y)
p=q==null?A.cK:q
return p==null?A.cD(p):p}return A.ed},
ew(a){if(a.w===8){if(a===u.S)return A.cI
if(a===u.i||a===u.H)return A.en
if(a===u.N)return A.eq
if(a===u.y)return A.bY}return null},
eg(a){var t=this,s=A.ec
if(A.U(t))s=A.e8
else if(t===u.K)s=A.cD
else if(A.a9(t)){s=A.ee
if(t===u.t)s=A.e4
else if(t===u.v)s=A.cE
else if(t===u.u)s=A.e1
else if(t===u.n)s=A.cC
else if(t===u.I)s=A.e3
else if(t===u.A)s=A.e6}else if(t===u.S)s=A.j
else if(t===u.N)s=A.J
else if(t===u.y)s=A.e0
else if(t===u.H)s=A.e7
else if(t===u.i)s=A.e2
else if(t===u.m)s=A.e5
t.a=s
return t.a(a)},
ed(a){var t=this
if(a==null)return A.a9(t)
return A.eP(v.typeUniverse,A.eN(a,t),t)},
ef(a){if(a==null)return!0
return this.x.b(a)},
er(a){var t,s=this
if(a==null)return A.a9(s)
t=s.f
if(a instanceof A.l)return!!a[t]
return!!J.T(a)[t]},
em(a){var t,s=this
if(a==null)return A.a9(s)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
t=s.f
if(a instanceof A.l)return!!a[t]
return!!J.T(a)[t]},
el(a){var t=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.l)return!!a[t.f]
return!0}if(typeof a=="function")return!0
return!1},
cJ(a){if(typeof a=="object"){if(a instanceof A.l)return u.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
ec(a){var t=this
if(a==null){if(A.a9(t))return a}else if(t.b(a))return a
throw A.t(A.cF(a,t),new Error())},
ee(a){var t=this
if(a==null||t.b(a))return a
throw A.t(A.cF(a,t),new Error())},
cF(a,b){return new A.ax("TypeError: "+A.cq(a,A.x(b,null)))},
cq(a,b){return A.aJ(a)+": type '"+A.x(A.ey(a),null)+"' is not a subtype of type '"+b+"'"},
z(a,b){return new A.ax("TypeError: "+A.cq(a,b))},
ej(a){var t=this
return t.x.b(a)||A.bU(v.typeUniverse,t).b(a)},
eo(a){return a!=null},
cD(a){if(a!=null)return a
throw A.t(A.z(a,"Object"),new Error())},
es(a){return!0},
e8(a){return a},
cK(a){return!1},
bY(a){return!0===a||!1===a},
e0(a){if(!0===a)return!0
if(!1===a)return!1
throw A.t(A.z(a,"bool"),new Error())},
e1(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.t(A.z(a,"bool?"),new Error())},
e2(a){if(typeof a=="number")return a
throw A.t(A.z(a,"double"),new Error())},
e3(a){if(typeof a=="number")return a
if(a==null)return a
throw A.t(A.z(a,"double?"),new Error())},
cI(a){return typeof a=="number"&&Math.floor(a)===a},
j(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.t(A.z(a,"int"),new Error())},
e4(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.t(A.z(a,"int?"),new Error())},
en(a){return typeof a=="number"},
e7(a){if(typeof a=="number")return a
throw A.t(A.z(a,"num"),new Error())},
cC(a){if(typeof a=="number")return a
if(a==null)return a
throw A.t(A.z(a,"num?"),new Error())},
eq(a){return typeof a=="string"},
J(a){if(typeof a=="string")return a
throw A.t(A.z(a,"String"),new Error())},
cE(a){if(typeof a=="string")return a
if(a==null)return a
throw A.t(A.z(a,"String?"),new Error())},
e5(a){if(A.cJ(a))return a
throw A.t(A.z(a,"JSObject"),new Error())},
e6(a){if(a==null)return a
if(A.cJ(a))return a
throw A.t(A.z(a,"JSObject?"),new Error())},
cL(a,b){var t,s,r
for(t="",s="",r=0;r<a.length;++r,s=", ")t+=s+A.x(a[r],b)
return t},
ev(a,b){var t,s,r,q,p,o,n=a.x,m=a.y
if(""===n)return"("+A.cL(m,b)+")"
t=m.length
s=n.split(",")
r=s.length-t
for(q="(",p="",o=0;o<t;++o,p=", "){q+=p
if(r===0)q+="{"
q+=A.x(m[o],b)
if(r>=0)q+=" "+s[r];++r}return q+"})"},
cG(a2,a3,a4){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=", ",a1=null
if(a4!=null){t=a4.length
if(a3==null)a3=A.A([],u.s)
else a1=a3.length
s=a3.length
for(r=t;r>0;--r)B.a.n(a3,"T"+(s+r))
for(q=u.X,p="<",o="",r=0;r<t;++r,o=a0){n=a3.length
m=n-1-r
if(!(m>=0))return A.b(a3,m)
p=p+o+a3[m]
l=a4[r]
k=l.w
if(!(k===2||k===3||k===4||k===5||l===q))p+=" extends "+A.x(l,a3)}p+=">"}else p=""
q=a2.x
j=a2.y
i=j.a
h=i.length
g=j.b
f=g.length
e=j.c
d=e.length
c=A.x(q,a3)
for(b="",a="",r=0;r<h;++r,a=a0)b+=a+A.x(i[r],a3)
if(f>0){b+=a+"["
for(a="",r=0;r<f;++r,a=a0)b+=a+A.x(g[r],a3)
b+="]"}if(d>0){b+=a+"{"
for(a="",r=0;r<d;r+=3,a=a0){b+=a
if(e[r+1])b+="required "
b+=A.x(e[r+2],a3)+" "+e[r]}b+="}"}if(a1!=null){a3.toString
a3.length=a1}return p+"("+b+") => "+c},
x(a,b){var t,s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){t=a.x
s=A.x(t,b)
r=t.w
return(r===11||r===12?"("+s+")":s)+"?"}if(m===7)return"FutureOr<"+A.x(a.x,b)+">"
if(m===8){q=A.eB(a.x)
p=a.y
return p.length>0?q+("<"+A.cL(p,b)+">"):q}if(m===10)return A.ev(a,b)
if(m===11)return A.cG(a,b,null)
if(m===12)return A.cG(a.x,b,a.y)
if(m===13){o=a.x
n=b.length
o=n-1-o
if(!(o>=0&&o<n))return A.b(b,o)
return b[o]}return"?"},
eB(a){var t=v.mangledGlobalNames[a]
if(t!=null)return t
return"minified:"+a},
e_(a,b){var t=a.tR[b]
while(typeof t=="string")t=a.tR[t]
return t},
dZ(a,b){var t,s,r,q,p,o=a.eT,n=o[b]
if(n==null)return A.bA(a,b,!1)
else if(typeof n=="number"){t=n
s=A.aA(a,5,"#")
r=A.bD(t)
for(q=0;q<t;++q)r[q]=s
p=A.az(a,b,r)
o[b]=p
return p}else return n},
dX(a,b){return A.cA(a.tR,b)},
dW(a,b){return A.cA(a.eT,b)},
bA(a,b,c){var t,s=a.eC,r=s.get(b)
if(r!=null)return r
t=A.cu(A.cs(a,null,b,!1))
s.set(b,t)
return t},
bB(a,b,c){var t,s,r=b.z
if(r==null)r=b.z=new Map()
t=r.get(c)
if(t!=null)return t
s=A.cu(A.cs(a,b,c,!0))
r.set(c,s)
return s},
dY(a,b,c){var t,s,r,q=b.Q
if(q==null)q=b.Q=new Map()
t=c.as
s=q.get(t)
if(s!=null)return s
r=A.bV(a,b,c.w===9?c.y:[c])
q.set(t,r)
return r},
H(a,b){b.a=A.eg
b.b=A.eh
return b},
aA(a,b,c){var t,s,r=a.eC.get(c)
if(r!=null)return r
t=new A.B(null,null)
t.w=b
t.as=c
s=A.H(a,t)
a.eC.set(c,s)
return s},
cy(a,b,c){var t,s=b.as+"?",r=a.eC.get(s)
if(r!=null)return r
t=A.dU(a,b,s,c)
a.eC.set(s,t)
return t},
dU(a,b,c,d){var t,s,r
if(d){t=b.w
s=!0
if(!A.U(b))if(!(b===u.P||b===u.T))if(t!==6)s=t===7&&A.a9(b.x)
if(s)return b
else if(t===1)return u.P}r=new A.B(null,null)
r.w=6
r.x=b
r.as=c
return A.H(a,r)},
cx(a,b,c){var t,s=b.as+"/",r=a.eC.get(s)
if(r!=null)return r
t=A.dS(a,b,s,c)
a.eC.set(s,t)
return t},
dS(a,b,c,d){var t,s
if(d){t=b.w
if(A.U(b)||b===u.K)return b
else if(t===1)return A.az(a,"cd",[b])
else if(b===u.P||b===u.T)return u.O}s=new A.B(null,null)
s.w=7
s.x=b
s.as=c
return A.H(a,s)},
dV(a,b){var t,s,r=""+b+"^",q=a.eC.get(r)
if(q!=null)return q
t=new A.B(null,null)
t.w=13
t.x=b
t.as=r
s=A.H(a,t)
a.eC.set(r,s)
return s},
ay(a){var t,s,r,q=a.length
for(t="",s="",r=0;r<q;++r,s=",")t+=s+a[r].as
return t},
dR(a){var t,s,r,q,p,o=a.length
for(t="",s="",r=0;r<o;r+=3,s=","){q=a[r]
p=a[r+1]?"!":":"
t+=s+q+p+a[r+2].as}return t},
az(a,b,c){var t,s,r,q=b
if(c.length>0)q+="<"+A.ay(c)+">"
t=a.eC.get(q)
if(t!=null)return t
s=new A.B(null,null)
s.w=8
s.x=b
s.y=c
if(c.length>0)s.c=c[0]
s.as=q
r=A.H(a,s)
a.eC.set(q,r)
return r},
bV(a,b,c){var t,s,r,q,p,o
if(b.w===9){t=b.x
s=b.y.concat(c)}else{s=c
t=b}r=t.as+(";<"+A.ay(s)+">")
q=a.eC.get(r)
if(q!=null)return q
p=new A.B(null,null)
p.w=9
p.x=t
p.y=s
p.as=r
o=A.H(a,p)
a.eC.set(r,o)
return o},
cz(a,b,c){var t,s,r="+"+(b+"("+A.ay(c)+")"),q=a.eC.get(r)
if(q!=null)return q
t=new A.B(null,null)
t.w=10
t.x=b
t.y=c
t.as=r
s=A.H(a,t)
a.eC.set(r,s)
return s},
cw(a,b,c){var t,s,r,q,p,o=b.as,n=c.a,m=n.length,l=c.b,k=l.length,j=c.c,i=j.length,h="("+A.ay(n)
if(k>0){t=m>0?",":""
h+=t+"["+A.ay(l)+"]"}if(i>0){t=m>0?",":""
h+=t+"{"+A.dR(j)+"}"}s=o+(h+")")
r=a.eC.get(s)
if(r!=null)return r
q=new A.B(null,null)
q.w=11
q.x=b
q.y=c
q.as=s
p=A.H(a,q)
a.eC.set(s,p)
return p},
bW(a,b,c,d){var t,s=b.as+("<"+A.ay(c)+">"),r=a.eC.get(s)
if(r!=null)return r
t=A.dT(a,b,c,s,d)
a.eC.set(s,t)
return t},
dT(a,b,c,d,e){var t,s,r,q,p,o,n,m
if(e){t=c.length
s=A.bD(t)
for(r=0,q=0;q<t;++q){p=c[q]
if(p.w===1){s[q]=p;++r}}if(r>0){o=A.Q(a,b,s,0)
n=A.a7(a,c,s,0)
return A.bW(a,o,n,c!==n)}}m=new A.B(null,null)
m.w=12
m.x=b
m.y=c
m.as=d
return A.H(a,m)},
cs(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
cu(a){var t,s,r,q,p,o,n,m=a.r,l=a.s
for(t=m.length,s=0;s<t;){r=m.charCodeAt(s)
if(r>=48&&r<=57)s=A.dM(s+1,r,m,l)
else if((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124)s=A.ct(a,s,m,l,!1)
else if(r===46)s=A.ct(a,s,m,l,!0)
else{++s
switch(r){case 44:break
case 58:l.push(!1)
break
case 33:l.push(!0)
break
case 59:l.push(A.O(a.u,a.e,l.pop()))
break
case 94:l.push(A.dV(a.u,l.pop()))
break
case 35:l.push(A.aA(a.u,5,"#"))
break
case 64:l.push(A.aA(a.u,2,"@"))
break
case 126:l.push(A.aA(a.u,3,"~"))
break
case 60:l.push(a.p)
a.p=l.length
break
case 62:A.dO(a,l)
break
case 38:A.dN(a,l)
break
case 63:q=a.u
l.push(A.cy(q,A.O(q,a.e,l.pop()),a.n))
break
case 47:q=a.u
l.push(A.cx(q,A.O(q,a.e,l.pop()),a.n))
break
case 40:l.push(-3)
l.push(a.p)
a.p=l.length
break
case 41:A.dL(a,l)
break
case 91:l.push(a.p)
a.p=l.length
break
case 93:p=l.splice(a.p)
A.cv(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-1)
break
case 123:l.push(a.p)
a.p=l.length
break
case 125:p=l.splice(a.p)
A.dQ(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-2)
break
case 43:o=m.indexOf("(",s)
l.push(m.substring(s,o))
l.push(-4)
l.push(a.p)
a.p=l.length
s=o+1
break
default:throw"Bad character "+r}}}n=l.pop()
return A.O(a.u,a.e,n)},
dM(a,b,c,d){var t,s,r=b-48
for(t=c.length;a<t;++a){s=c.charCodeAt(a)
if(!(s>=48&&s<=57))break
r=r*10+(s-48)}d.push(r)
return a},
ct(a,b,c,d,e){var t,s,r,q,p,o,n=b+1
for(t=c.length;n<t;++n){s=c.charCodeAt(n)
if(s===46){if(e)break
e=!0}else{if(!((((s|32)>>>0)-97&65535)<26||s===95||s===36||s===124))r=s>=48&&s<=57
else r=!0
if(!r)break}}q=c.substring(b,n)
if(e){t=a.u
p=a.e
if(p.w===9)p=p.x
o=A.e_(t,p.x)[q]
if(o==null)A.bO('No "'+q+'" in "'+A.dC(p)+'"')
d.push(A.bB(t,p,o))}else d.push(q)
return n},
dO(a,b){var t,s=a.u,r=A.cr(a,b),q=b.pop()
if(typeof q=="string")b.push(A.az(s,q,r))
else{t=A.O(s,a.e,q)
switch(t.w){case 11:b.push(A.bW(s,t,r,a.n))
break
default:b.push(A.bV(s,t,r))
break}}},
dL(a,b){var t,s,r,q=a.u,p=b.pop(),o=null,n=null
if(typeof p=="number")switch(p){case-1:o=b.pop()
break
case-2:n=b.pop()
break
default:b.push(p)
break}else b.push(p)
t=A.cr(a,b)
p=b.pop()
switch(p){case-3:p=b.pop()
if(o==null)o=q.sEA
if(n==null)n=q.sEA
s=A.O(q,a.e,p)
r=new A.bc()
r.a=t
r.b=o
r.c=n
b.push(A.cw(q,s,r))
return
case-4:b.push(A.cz(q,b.pop(),t))
return
default:throw A.d(A.aE("Unexpected state under `()`: "+A.n(p)))}},
dN(a,b){var t=b.pop()
if(0===t){b.push(A.aA(a.u,1,"0&"))
return}if(1===t){b.push(A.aA(a.u,4,"1&"))
return}throw A.d(A.aE("Unexpected extended operation "+A.n(t)))},
cr(a,b){var t=b.splice(a.p)
A.cv(a.u,a.e,t)
a.p=b.pop()
return t},
O(a,b,c){if(typeof c=="string")return A.az(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.dP(a,b,c)}else return c},
cv(a,b,c){var t,s=c.length
for(t=0;t<s;++t)c[t]=A.O(a,b,c[t])},
dQ(a,b,c){var t,s=c.length
for(t=2;t<s;t+=3)c[t]=A.O(a,b,c[t])},
dP(a,b,c){var t,s,r=b.w
if(r===9){if(c===0)return b.x
t=b.y
s=t.length
if(c<=s)return t[c-1]
c-=s
b=b.x
r=b.w}else if(c===0)return b
if(r!==8)throw A.d(A.aE("Indexed base must be an interface type"))
t=b.y
if(c<=t.length)return t[c-1]
throw A.d(A.aE("Bad index "+c+" for "+b.h(0)))},
eP(a,b,c){var t,s=b.d
if(s==null)s=b.d=new Map()
t=s.get(c)
if(t==null){t=A.o(a,b,null,c,null)
s.set(c,t)}return t},
o(a,b,c,d,e){var t,s,r,q,p,o,n,m,l,k,j
if(b===d)return!0
if(A.U(d))return!0
t=b.w
if(t===4)return!0
if(A.U(b))return!1
if(b.w===1)return!0
s=t===13
if(s)if(A.o(a,c[b.x],c,d,e))return!0
r=d.w
q=u.P
if(b===q||b===u.T){if(r===7)return A.o(a,b,c,d.x,e)
return d===q||d===u.T||r===6}if(d===u.K){if(t===7)return A.o(a,b.x,c,d,e)
return t!==6}if(t===7){if(!A.o(a,b.x,c,d,e))return!1
return A.o(a,A.bU(a,b),c,d,e)}if(t===6)return A.o(a,q,c,d,e)&&A.o(a,b.x,c,d,e)
if(r===7){if(A.o(a,b,c,d.x,e))return!0
return A.o(a,b,c,A.bU(a,d),e)}if(r===6)return A.o(a,b,c,q,e)||A.o(a,b,c,d.x,e)
if(s)return!1
q=t!==11
if((!q||t===12)&&d===u.Z)return!0
p=t===10
if(p&&d===u.J)return!0
if(r===12){if(b===u.g)return!0
if(t!==12)return!1
o=b.y
n=d.y
m=o.length
if(m!==n.length)return!1
c=c==null?o:o.concat(c)
e=e==null?n:n.concat(e)
for(l=0;l<m;++l){k=o[l]
j=n[l]
if(!A.o(a,k,c,j,e)||!A.o(a,j,e,k,c))return!1}return A.cH(a,b.x,c,d.x,e)}if(r===11){if(b===u.g)return!0
if(q)return!1
return A.cH(a,b,c,d,e)}if(t===8){if(r!==8)return!1
return A.ek(a,b,c,d,e)}if(p&&r===10)return A.ep(a,b,c,d,e)
return!1},
cH(a2,a3,a4,a5,a6){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
if(!A.o(a2,a3.x,a4,a5.x,a6))return!1
t=a3.y
s=a5.y
r=t.a
q=s.a
p=r.length
o=q.length
if(p>o)return!1
n=o-p
m=t.b
l=s.b
k=m.length
j=l.length
if(p+k<o+j)return!1
for(i=0;i<p;++i){h=r[i]
if(!A.o(a2,q[i],a6,h,a4))return!1}for(i=0;i<n;++i){h=m[i]
if(!A.o(a2,q[p+i],a6,h,a4))return!1}for(i=0;i<j;++i){h=m[n+i]
if(!A.o(a2,l[i],a6,h,a4))return!1}g=t.c
f=s.c
e=g.length
d=f.length
for(c=0,b=0;b<d;b+=3){a=f[b]
for(;;){if(c>=e)return!1
a0=g[c]
c+=3
if(a<a0)return!1
a1=g[c-2]
if(a0<a){if(a1)return!1
continue}h=f[b+1]
if(a1&&!h)return!1
h=g[c-1]
if(!A.o(a2,f[b+2],a6,h,a4))return!1
break}}while(c<e){if(g[c+1])return!1
c+=3}return!0},
ek(a,b,c,d,e){var t,s,r,q,p,o=b.x,n=d.x
while(o!==n){t=a.tR[o]
if(t==null)return!1
if(typeof t=="string"){o=t
continue}s=t[n]
if(s==null)return!1
r=s.length
q=r>0?new Array(r):v.typeUniverse.sEA
for(p=0;p<r;++p)q[p]=A.bB(a,b,s[p])
return A.cB(a,q,null,c,d.y,e)}return A.cB(a,b.y,null,c,d.y,e)},
cB(a,b,c,d,e,f){var t,s=b.length
for(t=0;t<s;++t)if(!A.o(a,b[t],d,e[t],f))return!1
return!0},
ep(a,b,c,d,e){var t,s=b.y,r=d.y,q=s.length
if(q!==r.length)return!1
if(b.x!==d.x)return!1
for(t=0;t<q;++t)if(!A.o(a,s[t],c,r[t],e))return!1
return!0},
a9(a){var t=a.w,s=!0
if(!(a===u.P||a===u.T))if(!A.U(a))if(t!==6)s=t===7&&A.a9(a.x)
return s},
U(a){var t=a.w
return t===2||t===3||t===4||t===5||a===u.X},
cA(a,b){var t,s,r=Object.keys(b),q=r.length
for(t=0;t<q;++t){s=r[t]
a[s]=b[s]}},
bD(a){return a>0?new Array(a):v.typeUniverse.sEA},
B:function B(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
bc:function bc(){this.c=this.b=this.a=null},
bz:function bz(a){this.a=a},
bb:function bb(){},
ax:function ax(a){this.a=a},
dw(a,b,c){return b.j("@<0>").S(c).j("ci<1,2>").a(A.eG(a,new A.af(b.j("@<0>").S(c).j("af<1,2>"))))},
ck(a){var t,s
if(A.c2(a))return"{...}"
t=new A.a6("")
try{s={}
B.a.n($.y,a)
t.a+="{"
s.a=!0
a.C(0,new A.br(s,t))
t.a+="}"}finally{if(0>=$.y.length)return A.b($.y,-1)
$.y.pop()}s=t.a
return s.charCodeAt(0)==0?s:s},
i:function i(){},
v:function v(){},
br:function br(a,b){this.a=a
this.b=b},
eu(a,b){var t,s,r,q=null
try{q=JSON.parse(a)}catch(s){t=A.cW(s)
r=String(t)
throw A.d(new A.bi(r))}r=A.bE(q)
return r},
bE(a){var t
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.be(a,Object.create(null))
for(t=0;t<a.length;++t)a[t]=A.bE(a[t])
return a},
ch(a,b,c){return new A.ag(a,b)},
ea(a){return a.ak()},
dJ(a,b){return new A.bw(a,[],A.eD())},
dK(a,b,c){var t,s=new A.a6(""),r=A.dJ(s,b)
r.I(a)
t=s.a
return t.charCodeAt(0)==0?t:t},
be:function be(a,b){this.a=a
this.b=b
this.c=null},
bf:function bf(a){this.a=a},
aG:function aG(){},
aI:function aI(){},
ag:function ag(a,b){this.a=a
this.b=b},
aQ:function aQ(a,b){this.a=a
this.b=b},
bn:function bn(){},
bp:function bp(a){this.b=a},
bo:function bo(a){this.a=a},
bx:function bx(){},
by:function by(a,b){this.a=a
this.b=b},
bw:function bw(a,b,c){this.c=a
this.a=b
this.b=c},
bT(a,b,c,d){var t,s=J.du(a,d)
if(a!==0&&b!=null)for(t=0;t<a;++t)s[t]=b
return s},
aT(a,b,c){var t,s=A.A([],c.j("p<0>"))
for(t=J.bQ(a);t.m();)B.a.n(s,c.a(t.gp()))
if(b)return s
s.$flags=1
return s},
cj(a,b){var t,s
if(Array.isArray(a))return A.A(a.slice(0),b.j("p<0>"))
t=A.A([],b.j("p<0>"))
for(s=J.bQ(a);s.m();)B.a.n(t,s.gp())
return t},
cn(a,b,c){var t=J.bQ(b)
if(!t.m())return a
if(c.length===0){do a+=A.n(t.gp())
while(t.m())}else{a+=A.n(t.gp())
while(t.m())a=a+c+A.n(t.gp())}return a},
aJ(a){if(typeof a=="number"||A.bY(a)||a==null)return J.aC(a)
if(typeof a=="string")return JSON.stringify(a)
return A.dy(a)},
aE(a){return new A.aD(a)},
c6(a){return new A.K(!1,null,null,a)},
b5(a,b,c,d,e){return new A.a5(b,c,!0,a,d,"Invalid value")},
dB(a,b,c){if(a>c)throw A.d(A.b5(a,0,c,"start",null))
if(a>b||b>c)throw A.d(A.b5(b,a,c,"end",null))
return b},
dA(a,b){return a},
cf(a,b,c,d){return new A.aK(b,!0,a,d,"Index out of range")},
dI(a){return new A.as(a)},
cp(a){return new A.b9(a)},
Z(a){return new A.aH(a)},
ds(a,b,c){var t,s
if(A.c2(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}t=A.A([],u.s)
B.a.n($.y,a)
try{A.et(a,t)}finally{if(0>=$.y.length)return A.b($.y,-1)
$.y.pop()}s=A.cn(b,u.R.a(t),", ")+c
return s.charCodeAt(0)==0?s:s},
cg(a,b,c){var t,s
if(A.c2(a))return b+"..."+c
t=new A.a6(b)
B.a.n($.y,a)
try{s=t
s.a=A.cn(s.a,a,", ")}finally{if(0>=$.y.length)return A.b($.y,-1)
$.y.pop()}t.a+=c
s=t.a
return s.charCodeAt(0)==0?s:s},
et(a,b){var t,s,r,q,p,o,n,m=a.gt(a),l=0,k=0
for(;;){if(!(l<80||k<3))break
if(!m.m())return
t=A.n(m.gp())
B.a.n(b,t)
l+=t.length+2;++k}if(!m.m()){if(k<=5)return
if(0>=b.length)return A.b(b,-1)
s=b.pop()
if(0>=b.length)return A.b(b,-1)
r=b.pop()}else{q=m.gp();++k
if(!m.m()){if(k<=4){B.a.n(b,A.n(q))
return}s=A.n(q)
if(0>=b.length)return A.b(b,-1)
r=b.pop()
l+=s.length+2}else{p=m.gp();++k
for(;m.m();q=p,p=o){o=m.gp();++k
if(k>100){for(;;){if(!(l>75&&k>3))break
if(0>=b.length)return A.b(b,-1)
l-=b.pop().length+2;--k}B.a.n(b,"...")
return}}r=A.n(q)
s=A.n(p)
l+=s.length+r.length+4}}if(k>b.length+2){l+=5
n="..."}else n=null
for(;;){if(!(l>80&&b.length>3))break
if(0>=b.length)return A.b(b,-1)
l-=b.pop().length+2
if(n==null){l+=5
n="..."}}if(n!=null)B.a.n(b,n)
B.a.n(b,r)
B.a.n(b,s)},
k:function k(){},
aD:function aD(a){this.a=a},
aq:function aq(){},
K:function K(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
a5:function a5(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
aK:function aK(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
as:function as(a){this.a=a},
b9:function b9(a){this.a=a},
aH:function aH(a){this.a=a},
ap:function ap(){},
bi:function bi(a){this.a=a},
c:function c(){},
am:function am(){},
l:function l(){},
a6:function a6(a){this.a=a},
bd:function bd(a){this.a=a},
cR(a,b){var t
if(b>0)t=a<0?b===6:a+b<=56
else t=!1
return t},
ce(a,b){var t,s,r,q=u.S,p=A.bT(4,0,!1,q),o=A.aT(b,!1,q)
o.$flags=3
t=$.cY()
s=J.dt(a,u.L)
for(r=0;r<a;++r)s[r]=A.bT(4,-1,!1,q)
return new A.bj(o,t,p,s)},
dn(a){var t,s,r=u.R,q=u.S,p=A.aT(r.a(a.i(0,"colors")),!0,q),o=A.ce(p.length,p)
for(t=o.d,s=0;s<p.length;++s)B.a.v(t,s,A.aT(r.a(J.da(a.i(0,"pieces"),s)),!0,q))
B.a.a0(o.c,0,A.aT(r.a(a.i(0,"faces")),!0,q))
o.e=A.j(a.i(0,"turn"))
o.f=A.j(a.i(0,"roll"))
o.r=A.j(a.i(0,"last"))
o.w=A.j(a.i(0,"winner"))
o.x=A.j(a.i(0,"version"))
o.y=A.J(a.i(0,"event"))
return o},
bj:function bj(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.r=_.f=_.e=0
_.w=-1
_.x=0
_.y="Roll to begin"},
bk:function bk(a){this.a=a},
bl:function bl(){},
eV(a){throw A.t(new A.aR("Field '"+a+"' has been assigned during initialization."),new Error())},
e9(a,b,c){u.Z.a(a)
if(A.j(c)>=1)return a.$1(b)
return a.$0()},
eF(a){var t,s,r=B.e.a8(A.J(a),null),q=J.bH(r)
if(q.i(r,"state")==null){t=A.aT(u.R.a(q.i(r,"colors")),!0,u.S)
return B.e.W(A.ce(t.length,t).P(),null)}s=A.dn(u.f.a(q.i(r,"state")))
if(!s.a5(A.j(q.i(r,"seat")),A.j(q.i(r,"version")),A.j(q.i(r,"action"))))return"null"
return B.e.W(s.P(),null)},
eR(){var t,s=v.G.globalThis
if(typeof A.c_()=="function")A.bO(A.c6("Attempting to rewrap a JS function."))
t=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.e9,A.c_())
t[$.c4()]=A.c_()
s.pocketLudo=t}},B={}
var w=[A,J,B]
var $={}
A.bR.prototype={}
J.aL.prototype={
D(a,b){return a===b},
gq(a){return A.b3(a)},
h(a){return"Instance of '"+A.b4(a)+"'"},
gl(a){return A.S(A.bX(this))}}
J.aN.prototype={
h(a){return String(a)},
gq(a){return a?519018:218159},
gl(a){return A.S(u.y)},
$ie:1,
$iR:1}
J.ac.prototype={
D(a,b){return null==b},
h(a){return"null"},
gq(a){return 0},
$ie:1}
J.ae.prototype={$im:1}
J.G.prototype={
gq(a){return 0},
h(a){return String(a)}}
J.b2.prototype={}
J.ar.prototype={}
J.D.prototype={
h(a){var t=a[$.cX()]
if(t==null)t=a[$.c4()]
if(t==null)return this.a1(a)
return"JavaScript function for "+J.aC(t)},
$ia_:1}
J.a1.prototype={
gq(a){return 0},
h(a){return String(a)}}
J.a2.prototype={
gq(a){return 0},
h(a){return String(a)}}
J.p.prototype={
n(a,b){A.I(a).c.a(b)
a.$flags&1&&A.bP(a,29)
a.push(b)},
a0(a,b,c){var t,s,r,q,p
A.I(a).j("c<1>").a(c)
a.$flags&2&&A.bP(a,"setAll")
t=a.length
if(b>t)A.bO(A.b5(b,0,t,"index",null))
for(s=c.length,r=0;r<s;++r,b=p){q=c[r]
p=b+1
if(!(b<t))return A.b(a,b)
a[b]=q}},
a6(a,b){var t,s
A.I(a).j("R(1)").a(b)
t=a.length
for(s=0;s<t;++s){if(b.$1(a[s]))return!0
if(a.length!==t)throw A.d(A.Z(a))}return!1},
ab(a,b){var t,s
A.I(a).j("R(1)").a(b)
t=a.length
for(s=0;s<t;++s){if(!b.$1(a[s]))return!1
if(a.length!==t)throw A.d(A.Z(a))}return!0},
gY(a){return a.length!==0},
h(a){return A.cg(a,"[","]")},
gt(a){return new J.X(a,a.length,A.I(a).j("X<1>"))},
gq(a){return A.b3(a)},
gk(a){return a.length},
i(a,b){A.j(b)
if(!(b>=0&&b<a.length))throw A.d(A.bg(a,b))
return a[b]},
v(a,b,c){A.I(a).c.a(c)
a.$flags&2&&A.bP(a)
if(!(b>=0&&b<a.length))throw A.d(A.bg(a,b))
a[b]=c},
$ic:1,
$if:1}
J.aM.prototype={
ag(a){var t,s,r
if(!Array.isArray(a))return null
t=a.$flags|0
if((t&4)!==0)s="const, "
else if((t&2)!==0)s="unmodifiable, "
else s=(t&1)!==0?"fixed, ":""
r="Instance of '"+A.b4(a)+"'"
if(s==="")return r
return r+" ("+s+"length: "+a.length+")"}}
J.bm.prototype={}
J.X.prototype={
gp(){var t=this.d
return t==null?this.$ti.c.a(t):t},
m(){var t,s=this,r=s.a,q=r.length
if(s.b!==q){r=A.cU(r)
throw A.d(r)}t=s.c
if(t>=q){s.d=null
return!1}s.d=r[t]
s.c=t+1
return!0}}
J.ad.prototype={
h(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gq(a){var t,s,r,q,p=a|0
if(a===p)return p&536870911
t=Math.abs(a)
s=Math.log(t)/0.6931471805599453|0
r=Math.pow(2,s)
q=t<1?t/r:r/t
return((q*9007199254740992|0)+(q*3542243181176521|0))*599197+s*1259&536870911},
E(a,b){var t=a%b
if(t===0)return 0
if(t>0)return t
return t+b},
U(a,b){var t
if(a>0)t=this.a4(a,b)
else{t=b>31?31:b
t=a>>t>>>0}return t},
a4(a,b){return b>31?0:a>>>b},
gl(a){return A.S(u.H)},
$ih:1,
$iV:1}
J.ab.prototype={
gl(a){return A.S(u.S)},
$ie:1,
$ia:1}
J.aO.prototype={
gl(a){return A.S(u.i)},
$ie:1}
J.a0.prototype={
F(a,b,c){return a.substring(b,A.dB(b,c,a.length))},
h(a){return a},
gq(a){var t,s,r
for(t=a.length,s=0,r=0;r<t;++r){s=s+a.charCodeAt(r)&536870911
s=s+((s&524287)<<10)&536870911
s^=s>>6}s=s+((s&67108863)<<3)&536870911
s^=s>>11
return s+((s&16383)<<15)&536870911},
gl(a){return A.S(u.N)},
gk(a){return a.length},
i(a,b){A.j(b)
if(b>=a.length)throw A.d(A.bg(a,b))
return a[b]},
$ie:1,
$iq:1}
A.aR.prototype={
h(a){return"LateInitializationError: "+this.a}}
A.aa.prototype={}
A.M.prototype={
gt(a){var t=this
return new A.a3(t,t.gk(t),A.bF(t).j("a3<M.E>"))},
gA(a){return this.gk(this)===0}}
A.a3.prototype={
gp(){var t=this.d
return t==null?this.$ti.c.a(t):t},
m(){var t,s=this,r=s.a,q=J.bH(r),p=q.gk(r)
if(s.b!==p)throw A.d(A.Z(r))
t=s.c
if(t>=p){s.d=null
return!1}s.d=q.H(r,t);++s.c
return!0}}
A.u.prototype={}
A.ao.prototype={}
A.bt.prototype={
u(a){var t,s,r=this,q=new RegExp(r.a).exec(a)
if(q==null)return null
t=Object.create(null)
s=r.b
if(s!==-1)t.arguments=q[s+1]
s=r.c
if(s!==-1)t.argumentsExpr=q[s+1]
s=r.d
if(s!==-1)t.expr=q[s+1]
s=r.e
if(s!==-1)t.method=q[s+1]
s=r.f
if(s!==-1)t.receiver=q[s+1]
return t}}
A.an.prototype={
h(a){return"Null check operator used on a null value"}}
A.aP.prototype={
h(a){var t,s=this,r="NoSuchMethodError: method not found: '",q=s.b
if(q==null)return"NoSuchMethodError: "+s.a
t=s.c
if(t==null)return r+q+"' ("+s.a+")"
return r+q+"' on '"+t+"' ("+s.a+")"}}
A.ba.prototype={
h(a){var t=this.a
return t.length===0?"Error":"Error: "+t}}
A.bs.prototype={
h(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.F.prototype={
h(a){var t=this.constructor,s=t==null?null:t.name
return"Closure '"+A.cV(s==null?"unknown":s)+"'"},
$ia_:1,
gaj(){return this},
$C:"$1",
$R:1,
$D:null}
A.aF.prototype={$C:"$2",$R:2}
A.b8.prototype={}
A.b7.prototype={
h(a){var t=this.$static_name
if(t==null)return"Closure of unknown static method"
return"Closure '"+A.cV(t)+"'"}}
A.Y.prototype={
D(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.Y))return!1
return this.$_target===b.$_target&&this.a===b.a},
gq(a){return(A.eT(this.a)^A.b3(this.$_target))>>>0},
h(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.b4(this.a)+"'")}}
A.b6.prototype={
h(a){return"RuntimeError: "+this.a}}
A.af.prototype={
gk(a){return this.a},
gA(a){return this.a===0},
gB(){return new A.L(this,this.$ti.j("L<1>"))},
i(a,b){var t,s,r,q,p=null
if(typeof b=="string"){t=this.b
if(t==null)return p
s=t[b]
r=s==null?p:s.b
return r}else if(typeof b=="number"&&(b&0x3fffffff)===b){q=this.c
if(q==null)return p
s=q[b]
r=s==null?p:s.b
return r}else return this.ae(b)},
ae(a){var t,s,r=this.d
if(r==null)return null
t=r[J.bh(a)&1073741823]
s=this.X(t,a)
if(s<0)return null
return t[s].b},
v(a,b,c){var t,s,r,q,p,o,n=this,m=n.$ti
m.c.a(b)
m.y[1].a(c)
if(typeof b=="string"){t=n.b
n.R(t==null?n.b=n.M():t,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){s=n.c
n.R(s==null?n.c=n.M():s,b,c)}else{r=n.d
if(r==null)r=n.d=n.M()
q=J.bh(b)&1073741823
p=r[q]
if(p==null)r[q]=[n.N(b,c)]
else{o=n.X(p,b)
if(o>=0)p[o].b=c
else p.push(n.N(b,c))}}},
C(a,b){var t,s,r=this
r.$ti.j("~(1,2)").a(b)
t=r.e
s=r.r
while(t!=null){b.$2(t.a,t.b)
if(s!==r.r)throw A.d(A.Z(r))
t=t.c}},
R(a,b,c){var t,s=this.$ti
s.c.a(b)
s.y[1].a(c)
t=a[b]
if(t==null)a[b]=this.N(b,c)
else t.b=c},
N(a,b){var t=this,s=t.$ti,r=new A.bq(s.c.a(a),s.y[1].a(b))
if(t.e==null)t.e=t.f=r
else t.f=t.f.c=r;++t.a
t.r=t.r+1&1073741823
return r},
X(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.d9(a[s].a,b))return s
return-1},
h(a){return A.ck(this)},
M(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t},
$ici:1}
A.bq.prototype={}
A.L.prototype={
gk(a){return this.a.a},
gA(a){return this.a.a===0},
gt(a){var t=this.a
return new A.aS(t,t.r,t.e,this.$ti.j("aS<1>"))}}
A.aS.prototype={
gp(){return this.d},
m(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.d(A.Z(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=t.a
s.c=t.c
return!0}}}
A.bJ.prototype={
$1(a){return this.a(a)},
$S:0}
A.bK.prototype={
$2(a,b){return this.a(a,b)},
$S:3}
A.bL.prototype={
$1(a){return this.a(A.J(a))},
$S:4}
A.N.prototype={
gl(a){return B.y},
V(a,b,c){var t=new Uint8Array(a,b,c)
return t},
$ie:1,
$iN:1}
A.ak.prototype={
ga7(a){if(((a.$flags|0)&2)!==0)return new A.bC(a.buffer)
else return a.buffer}}
A.bC.prototype={
V(a,b,c){var t=A.dx(this.a,b,c)
t.$flags=3
return t}}
A.ah.prototype={
gl(a){return B.z},
$ie:1,
$icb:1}
A.a4.prototype={
gk(a){return a.length},
$iw:1}
A.ai.prototype={
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ic:1,
$if:1}
A.aj.prototype={$ic:1,$if:1}
A.aV.prototype={
gl(a){return B.A},
$ie:1}
A.aW.prototype={
gl(a){return B.B},
$ie:1}
A.aX.prototype={
gl(a){return B.C},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.aY.prototype={
gl(a){return B.D},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.aZ.prototype={
gl(a){return B.E},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.b_.prototype={
gl(a){return B.F},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.b0.prototype={
gl(a){return B.G},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.al.prototype={
gl(a){return B.H},
gk(a){return a.length},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.b1.prototype={
gl(a){return B.I},
gk(a){return a.length},
i(a,b){A.j(b)
A.P(b,a,a.length)
return a[b]},
$ie:1}
A.at.prototype={}
A.au.prototype={}
A.av.prototype={}
A.aw.prototype={}
A.B.prototype={
j(a){return A.bB(v.typeUniverse,this,a)},
S(a){return A.dY(v.typeUniverse,this,a)}}
A.bc.prototype={}
A.bz.prototype={
h(a){return A.x(this.a,null)}}
A.bb.prototype={
h(a){return this.a}}
A.ax.prototype={}
A.i.prototype={
gt(a){return new A.a3(a,a.length,A.aB(a).j("a3<i.E>"))},
H(a,b){if(!(b<a.length))return A.b(a,b)
return a[b]},
gY(a){return a.length!==0},
h(a){return A.cg(a,"[","]")}}
A.v.prototype={
C(a,b){var t,s,r,q=A.bF(this)
q.j("~(v.K,v.V)").a(b)
for(t=this.gB(),t=t.gt(t),q=q.j("v.V");t.m();){s=t.gp()
r=this.i(0,s)
b.$2(s,r==null?q.a(r):r)}},
gk(a){var t=this.gB()
return t.gk(t)},
gA(a){var t=this.gB()
return t.gA(t)},
h(a){return A.ck(this)},
$iaU:1}
A.br.prototype={
$2(a,b){var t,s=this.a
if(!s.a)this.b.a+=", "
s.a=!1
s=this.b
t=A.n(a)
s.a=(s.a+=t)+": "
t=A.n(b)
s.a+=t},
$S:1}
A.be.prototype={
i(a,b){var t,s=this.b
if(s==null)return this.c.i(0,b)
else if(typeof b!="string")return null
else{t=s[b]
return typeof t=="undefined"?this.a3(b):t}},
gk(a){return this.b==null?this.c.a:this.G().length},
gA(a){return this.gk(0)===0},
gB(){if(this.b==null){var t=this.c
return new A.L(t,t.$ti.j("L<1>"))}return new A.bf(this)},
C(a,b){var t,s,r,q,p=this
u.w.a(b)
if(p.b==null)return p.c.C(0,b)
t=p.G()
for(s=0;s<t.length;++s){r=t[s]
q=p.b[r]
if(typeof q=="undefined"){q=A.bE(p.a[r])
p.b[r]=q}b.$2(r,q)
if(t!==p.c)throw A.d(A.Z(p))}},
G(){var t=u.M.a(this.c)
if(t==null)t=this.c=A.A(Object.keys(this.a),u.s)
return t},
a3(a){var t
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
t=A.bE(this.a[a])
return this.b[a]=t}}
A.bf.prototype={
gk(a){return this.a.gk(0)},
H(a,b){var t=this.a
if(t.b==null)t=t.gB().H(0,b)
else{t=t.G()
if(!(b<t.length))return A.b(t,b)
t=t[b]}return t},
gt(a){var t=this.a
if(t.b==null){t=t.gB()
t=t.gt(t)}else{t=t.G()
t=new J.X(t,t.length,A.I(t).j("X<1>"))}return t}}
A.aG.prototype={}
A.aI.prototype={}
A.ag.prototype={
h(a){var t=A.aJ(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+t}}
A.aQ.prototype={
h(a){return"Cyclic error in JSON stringify"}}
A.bn.prototype={
a8(a,b){var t=A.eu(a,this.ga9().a)
return t},
W(a,b){var t=A.dK(a,this.gaa().b,null)
return t},
gaa(){return B.w},
ga9(){return B.v}}
A.bp.prototype={}
A.bo.prototype={}
A.bx.prototype={
a_(a){var t,s,r,q,p,o,n=a.length
for(t=this.c,s=0,r=0;r<n;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<n&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)t.a+=B.d.F(a,s,r)
s=r+1
p=A.r(92)
t.a+=p
p=A.r(117)
t.a+=p
p=A.r(100)
t.a+=p
p=q>>>8&15
p=A.r(p<10?48+p:87+p)
t.a+=p
p=q>>>4&15
p=A.r(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.r(p<10?48+p:87+p)
t.a+=p}}continue}if(q<32){if(r>s)t.a+=B.d.F(a,s,r)
s=r+1
p=A.r(92)
t.a+=p
switch(q){case 8:p=A.r(98)
t.a+=p
break
case 9:p=A.r(116)
t.a+=p
break
case 10:p=A.r(110)
t.a+=p
break
case 12:p=A.r(102)
t.a+=p
break
case 13:p=A.r(114)
t.a+=p
break
default:p=A.r(117)
t.a+=p
p=A.r(48)
t.a=(t.a+=p)+p
p=q>>>4&15
p=A.r(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.r(p<10?48+p:87+p)
t.a+=p
break}}else if(q===34||q===92){if(r>s)t.a+=B.d.F(a,s,r)
s=r+1
p=A.r(92)
t.a+=p
p=A.r(q)
t.a+=p}}if(s===0)t.a+=a
else if(s<n)t.a+=B.d.F(a,s,n)},
J(a){var t,s,r,q
for(t=this.a,s=t.length,r=0;r<s;++r){q=t[r]
if(a==null?q==null:a===q)throw A.d(new A.aQ(a,null))}B.a.n(t,a)},
I(a){var t,s,r,q,p=this
if(p.Z(a))return
p.J(a)
try{t=p.b.$1(a)
if(!p.Z(t)){r=A.ch(a,null,p.gT())
throw A.d(r)}r=p.a
if(0>=r.length)return A.b(r,-1)
r.pop()}catch(q){s=A.cW(q)
r=A.ch(a,s,p.gT())
throw A.d(r)}},
Z(a){var t,s,r=this
if(typeof a=="number"){if(!isFinite(a))return!1
r.c.a+=B.r.h(a)
return!0}else if(a===!0){r.c.a+="true"
return!0}else if(a===!1){r.c.a+="false"
return!0}else if(a==null){r.c.a+="null"
return!0}else if(typeof a=="string"){t=r.c
t.a+='"'
r.a_(a)
t.a+='"'
return!0}else if(u.j.b(a)){r.J(a)
r.ah(a)
t=r.a
if(0>=t.length)return A.b(t,-1)
t.pop()
return!0}else if(a instanceof A.v){r.J(a)
s=r.ai(a)
t=r.a
if(0>=t.length)return A.b(t,-1)
t.pop()
return s}else return!1},
ah(a){var t,s=this.c
s.a+="["
if(J.dc(a)){if(0>=a.length)return A.b(a,0)
this.I(a[0])
for(t=1;t<a.length;++t){s.a+=","
this.I(a[t])}}s.a+="]"},
ai(a){var t,s,r,q,p,o,n=this,m={}
if(a.gA(a)){n.c.a+="{}"
return!0}t=a.gk(a)*2
s=A.bT(t,null,!1,u.X)
r=m.a=0
m.b=!0
a.C(0,new A.by(m,s))
if(!m.b)return!1
q=n.c
q.a+="{"
for(p='"';r<t;r+=2,p=',"'){q.a+=p
n.a_(A.J(s[r]))
q.a+='":'
o=r+1
if(!(o<t))return A.b(s,o)
n.I(s[o])}q.a+="}"
return!0}}
A.by.prototype={
$2(a,b){var t,s
if(typeof a!="string")this.a.b=!1
t=this.b
s=this.a
B.a.v(t,s.a++,a)
B.a.v(t,s.a++,b)},
$S:1}
A.bw.prototype={
gT(){var t=this.c.a
return t.charCodeAt(0)==0?t:t}}
A.k.prototype={}
A.aD.prototype={
h(a){var t=this.a
if(t!=null)return"Assertion failed: "+A.aJ(t)
return"Assertion failed"}}
A.aq.prototype={}
A.K.prototype={
gL(){return"Invalid argument"+(!this.a?"(s)":"")},
gK(){return""},
h(a){var t=this,s=t.c,r=s==null?"":" ("+s+")",q=t.d,p=q==null?"":": "+A.n(q),o=t.gL()+r+p
if(!t.a)return o
return o+t.gK()+": "+A.aJ(t.gO())},
gO(){return this.b}}
A.a5.prototype={
gO(){return A.cC(this.b)},
gL(){return"RangeError"},
gK(){var t,s=this.e,r=this.f
if(s==null)t=r!=null?": Not less than or equal to "+A.n(r):""
else if(r==null)t=": Not greater than or equal to "+A.n(s)
else if(r>s)t=": Not in inclusive range "+A.n(s)+".."+A.n(r)
else t=r<s?": Valid value range is empty":": Only valid value is "+A.n(s)
return t}}
A.aK.prototype={
gO(){return A.j(this.b)},
gL(){return"RangeError"},
gK(){if(A.j(this.b)<0)return": index must not be negative"
var t=this.f
if(t===0)return": no indices are valid"
return": index should be less than "+t},
gk(a){return this.f}}
A.as.prototype={
h(a){return"Unsupported operation: "+this.a}}
A.b9.prototype={
h(a){return"UnimplementedError: "+this.a}}
A.aH.prototype={
h(a){var t=this.a
if(t==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.aJ(t)+"."}}
A.ap.prototype={
h(a){return"Stack Overflow"},
$ik:1}
A.bi.prototype={
h(a){var t=this.a,s=""!==t?"FormatException: "+t:"FormatException"
return s}}
A.c.prototype={
gk(a){var t,s=this.gt(this)
for(t=0;s.m();)++t
return t},
H(a,b){var t,s
A.dA(b,"index")
t=this.gt(this)
for(s=b;t.m();){if(s===0)return t.gp();--s}throw A.d(A.cf(b,b-s,this,"index"))},
h(a){return A.ds(this,"(",")")}}
A.am.prototype={
gq(a){return A.l.prototype.gq.call(this,0)},
h(a){return"null"}}
A.l.prototype={$il:1,
D(a,b){return this===b},
gq(a){return A.b3(this)},
h(a){return"Instance of '"+A.b4(this)+"'"},
gl(a){return A.eI(this)},
toString(){return this.h(this)}}
A.a6.prototype={
gk(a){return this.a.length},
h(a){var t=this.a
return t.charCodeAt(0)==0?t:t},
$idD:1}
A.bd.prototype={
a2(){var t=self.crypto
if(t!=null)if(t.getRandomValues!=null)return
throw A.d(A.dI("No source of cryptographically secure random numbers available."))},
af(a){var t,s,r,q,p,o,n,m,l=null
if(a<=0||a>4294967296)throw A.d(new A.a5(l,l,!1,l,l,"max must be in range 0 < max \u2264 2^32, was "+a))
if(a>255)if(a>65535)t=a>16777215?4:3
else t=2
else t=1
s=this.a
s.$flags&2&&A.bP(s,11)
s.setUint32(0,0,!1)
r=4-t
q=A.j(Math.pow(256,t))
for(p=a-1,o=(a&p)===0;;){crypto.getRandomValues(J.db(B.x.ga7(s),r,t))
n=s.getUint32(0,!1)
if(o)return(n&p)>>>0
m=n%a
if(n-m+a<q)return m}},
$idz:1}
A.bj.prototype={
gac(){var t,s,r,q,p,o,n,m,l=this.d,k=this.e
if(!(k>=0&&k<l.length))return A.b(l,k)
t=this.f
s=t===6
r=null
q=0
for(;p=l[k],o=p.length,q<o;++q){n=p[q]
if(t>0)m=n<0?s:n+t<=56
else m=!1
if(!m)continue
m=r==null
if(!m){if(r>>>0!==r||r>=o)return A.b(p,r)
p=p[r]!==n}else p=!1
if(p)return null
if(m)r=q}return r},
a5(a,b,c){var t,s,r,q,p,o,n,m,l=this
if(l.w>=0||l.e!==a||l.x!==b)return!1
t=l.f
if(t===0){if(c!==-1)return!1
t=l.e
s=l.a
r=s.length
if(!(t>=0&&t<r))return A.b(s,t)
t=s[t]
q=l.b.af(6)+1
l.r=l.f=q
B.a.v(l.c,t,q)
q=l.e
if(!(q>=0&&q<r))return A.b(s,q)
s=s[q]
if(!(s>=0&&s<4))return A.b(B.b,s)
l.y=B.b[s]+" rolled "+l.f
t=l.d
if(!(q<t.length))return A.b(t,q)
if(B.a.a6(t[q],new A.bk(l))){++l.x
return!0}l.y+=" \xb7 No move"
p=!1}else{s=!0
if(c>=0)if(c<4){s=l.d
r=l.e
if(!(r>=0&&r<s.length))return A.b(s,r)
r=s[r]
if(!(c>=0&&c<r.length))return A.b(r,c)
r=!A.cR(r[c],t)
s=r}if(s)return!1
s=l.d
r=l.e
if(!(r>=0&&r<s.length))return A.b(s,r)
r=s[r]
if(!(c>=0&&c<r.length))return A.b(r,c)
q=r[c]
o=q<0?0:q+t
B.a.v(r,c,o)
n=l.ad(o,!0)
p=n||o===56
if(n){t=l.e
r=l.a
if(!(t>=0&&t<r.length))return A.b(r,t)
q=r[t]
if(!(q>=0&&q<4))return A.b(B.b,q)
q=B.b[q]+" captured!"
m=q
q=r
r=t
t=m}else{t=l.e
r=l.a
q=r.length
if(o===56){if(!(t>=0&&t<q))return A.b(r,t)
q=r[t]
if(!(q>=0&&q<4))return A.b(B.b,q)
q=B.b[q]+" reached home!"}else{if(!(t>=0&&t<q))return A.b(r,t)
q=r[t]
if(!(q>=0&&q<4))return A.b(B.b,q)
q=B.b[q]+" moved \xb7 "+l.f}m=q
q=r
r=t
t=m}l.y=t
if(!(r>=0&&r<s.length))return A.b(s,r)
if(B.a.ab(s[r],new A.bl()))l.w=l.e
else if(o===56){t=l.e
if(!(t>=0&&t<q.length))return A.b(q,t)
t=q[t]
if(!(t>=0&&t<4))return A.b(B.b,t)
l.y=B.b[t]+" reached home! Roll again."}t=s}if(!p&&l.f!==6&&l.w<0)l.e=B.c.E(l.e+1,t.length)
l.f=0;++l.x
return!0},
ad(a,b){var t,s,r,q,p,o,n,m,l,k,j=this
if(a<51){t=B.c.E(a,13)
t=t===0||t===8}else t=!0
if(t)return!1
for(t=j.d,s=j.a,r=s.length,q=!1,p=0;p<t.length;++p){if(p===j.e)continue
for(o=0;o<4;++o){if(!(p<t.length))return A.b(t,p)
n=t[p]
if(!(o<n.length))return A.b(n,o)
m=n[o]
l=!1
if(m>=0)if(m<51){if(!(p<r))return A.b(s,p)
l=B.c.E(13*s[p]+m,52)
k=j.e
if(!(k>=0&&k<r))return A.b(s,k)
k=l===B.c.E(13*s[k]+a,52)
l=k}if(l){B.a.v(n,o,-1)
q=!0}}}return q},
P(){var t,s,r,q,p,o,n=this,m=A.A([],u.q)
for(t=n.d,s=t.length,r=u.S,q=0;q<t.length;t.length===s||(0,A.cU)(t),++q){p=A.cj(t[q],r)
m.push(p)}t=n.e
s=n.f
p=n.r
o=n.gac()
r=A.cj(n.c,r)
return A.dw(["colors",n.a,"pieces",m,"turn",t,"roll",s,"last",p,"forced",o,"faces",r,"winner",n.w,"version",n.x,"event",n.y],u.N,u.z)}}
A.bk.prototype={
$1(a){return A.cR(A.j(a),this.a.f)},
$S:2}
A.bl.prototype={
$1(a){return A.j(a)===56},
$S:2};(function aliases(){var t=J.G.prototype
t.a1=t.h})();(function installTearOffs(){var t=hunkHelpers._static_1
t(A,"eD","ea",0)
t(A,"c_","eF",5)})();(function inheritance(){var t=hunkHelpers.mixin,s=hunkHelpers.inherit,r=hunkHelpers.inheritMany
s(A.l,null)
r(A.l,[A.bR,J.aL,A.ao,J.X,A.k,A.c,A.a3,A.u,A.bt,A.bs,A.F,A.v,A.bq,A.aS,A.bC,A.B,A.bc,A.bz,A.i,A.aG,A.aI,A.bx,A.ap,A.bi,A.am,A.a6,A.bd,A.bj])
r(J.aL,[J.aN,J.ac,J.ae,J.a1,J.a2,J.ad,J.a0])
r(J.ae,[J.G,J.p,A.N,A.ak])
r(J.G,[J.b2,J.ar,J.D])
s(J.aM,A.ao)
s(J.bm,J.p)
r(J.ad,[J.ab,J.aO])
r(A.k,[A.aR,A.aq,A.aP,A.ba,A.b6,A.bb,A.ag,A.aD,A.K,A.as,A.b9,A.aH])
s(A.aa,A.c)
r(A.aa,[A.M,A.L])
s(A.an,A.aq)
r(A.F,[A.aF,A.b8,A.bJ,A.bL,A.bk,A.bl])
r(A.b8,[A.b7,A.Y])
r(A.v,[A.af,A.be])
r(A.aF,[A.bK,A.br,A.by])
r(A.ak,[A.ah,A.a4])
r(A.a4,[A.at,A.av])
s(A.au,A.at)
s(A.ai,A.au)
s(A.aw,A.av)
s(A.aj,A.aw)
r(A.ai,[A.aV,A.aW])
r(A.aj,[A.aX,A.aY,A.aZ,A.b_,A.b0,A.al,A.b1])
s(A.ax,A.bb)
s(A.bf,A.M)
s(A.aQ,A.ag)
s(A.bn,A.aG)
r(A.aI,[A.bp,A.bo])
s(A.bw,A.bx)
r(A.K,[A.a5,A.aK])
t(A.at,A.i)
t(A.au,A.u)
t(A.av,A.i)
t(A.aw,A.u)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{a:"int",h:"double",V:"num",q:"String",R:"bool",am:"Null",f:"List",l:"Object",aU:"Map",m:"JSObject"},mangledNames:{},types:["@(@)","~(l?,l?)","R(a)","@(@,q)","@(q)","q(q)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.dX(v.typeUniverse,JSON.parse('{"D":"G","b2":"G","ar":"G","f_":"N","aN":{"R":[],"e":[]},"ac":{"e":[]},"ae":{"m":[]},"G":{"m":[]},"p":{"f":["1"],"m":[],"c":["1"]},"aM":{"ao":[]},"bm":{"p":["1"],"f":["1"],"m":[],"c":["1"]},"ad":{"h":[],"V":[]},"ab":{"h":[],"a":[],"V":[],"e":[]},"aO":{"h":[],"V":[],"e":[]},"a0":{"q":[],"e":[]},"aR":{"k":[]},"aa":{"c":["1"]},"M":{"c":["1"]},"an":{"k":[]},"aP":{"k":[]},"ba":{"k":[]},"F":{"a_":[]},"aF":{"a_":[]},"b8":{"a_":[]},"b7":{"a_":[]},"Y":{"a_":[]},"b6":{"k":[]},"af":{"v":["1","2"],"ci":["1","2"],"aU":["1","2"],"v.K":"1","v.V":"2"},"L":{"c":["1"]},"N":{"m":[],"e":[]},"ak":{"m":[]},"ah":{"cb":[],"m":[],"e":[]},"a4":{"w":["1"],"m":[]},"ai":{"i":["h"],"f":["h"],"w":["h"],"m":[],"c":["h"],"u":["h"]},"aj":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"]},"aV":{"i":["h"],"f":["h"],"w":["h"],"m":[],"c":["h"],"u":["h"],"e":[],"i.E":"h"},"aW":{"i":["h"],"f":["h"],"w":["h"],"m":[],"c":["h"],"u":["h"],"e":[],"i.E":"h"},"aX":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"aY":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"aZ":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"b_":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"b0":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"al":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"b1":{"i":["a"],"f":["a"],"w":["a"],"m":[],"c":["a"],"u":["a"],"e":[],"i.E":"a"},"bb":{"k":[]},"ax":{"k":[]},"v":{"aU":["1","2"]},"be":{"v":["q","@"],"aU":["q","@"],"v.K":"q","v.V":"@"},"bf":{"M":["q"],"c":["q"],"M.E":"q"},"ag":{"k":[]},"aQ":{"k":[]},"h":{"V":[]},"a":{"V":[]},"f":{"c":["1"]},"aD":{"k":[]},"aq":{"k":[]},"K":{"k":[]},"a5":{"k":[]},"aK":{"k":[]},"as":{"k":[]},"b9":{"k":[]},"aH":{"k":[]},"ap":{"k":[]},"a6":{"dD":[]},"bd":{"dz":[]},"dr":{"f":["a"],"c":["a"]},"dH":{"f":["a"],"c":["a"]},"dG":{"f":["a"],"c":["a"]},"dp":{"f":["a"],"c":["a"]},"dE":{"f":["a"],"c":["a"]},"dq":{"f":["a"],"c":["a"]},"dF":{"f":["a"],"c":["a"]},"dl":{"f":["h"],"c":["h"]},"dm":{"f":["h"],"c":["h"]}}'))
A.dW(v.typeUniverse,JSON.parse('{"aa":1,"a4":1,"aG":2,"aI":2}'))
var u=(function rtii(){var t=A.c0
return{C:t("k"),Z:t("a_"),R:t("c<@>"),q:t("p<f<a>>"),s:t("p<q>"),b:t("p<@>"),T:t("ac"),m:t("m"),g:t("D"),p:t("w<@>"),j:t("f<@>"),L:t("f<a>"),f:t("aU<@,@>"),P:t("am"),K:t("l"),J:t("f1"),N:t("q"),k:t("e"),o:t("ar"),y:t("R"),i:t("h"),z:t("@"),S:t("a"),O:t("cd<am>?"),A:t("m?"),M:t("f<@>?"),X:t("l?"),v:t("q?"),u:t("R?"),I:t("h?"),t:t("a?"),n:t("V?"),H:t("V"),w:t("~(q,@)")}})();(function constants(){var t=hunkHelpers.makeConstList
B.q=J.aL.prototype
B.a=J.p.prototype
B.c=J.ab.prototype
B.r=J.ad.prototype
B.d=J.a0.prototype
B.t=J.D.prototype
B.u=J.ae.prototype
B.x=A.ah.prototype
B.j=J.b2.prototype
B.f=J.ar.prototype
B.h=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.k=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.p=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.l=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.o=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.n=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.m=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.i=function(hooks) { return hooks; }

B.e=new A.bn()
B.v=new A.bo(null)
B.w=new A.bp(null)
B.b=t(["Red","Green","Yellow","Blue"],u.s)
B.y=A.C("eX")
B.z=A.C("cb")
B.A=A.C("dl")
B.B=A.C("dm")
B.C=A.C("dp")
B.D=A.C("dq")
B.E=A.C("dr")
B.F=A.C("dE")
B.G=A.C("dF")
B.H=A.C("dG")
B.I=A.C("dH")})();(function staticFields(){$.bv=null
$.y=A.A([],A.c0("p<l>"))
$.cl=null
$.c9=null
$.c8=null
$.cQ=null
$.cM=null
$.cT=null
$.bG=null
$.bM=null
$.c1=null})();(function lazyInitializers(){var t=hunkHelpers.lazyFinal
t($,"eZ","cX",()=>A.cP("_$dart_dartClosure"))
t($,"eY","c4",()=>A.cP("_$dart_dartClosure_dartJSInterop"))
t($,"fc","d8",()=>A.A([new J.aM()],A.c0("p<ao>")))
t($,"f2","cZ",()=>A.E(A.bu({
toString:function(){return"$receiver$"}})))
t($,"f3","d_",()=>A.E(A.bu({$method$:null,
toString:function(){return"$receiver$"}})))
t($,"f4","d0",()=>A.E(A.bu(null)))
t($,"f5","d1",()=>A.E(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"f8","d4",()=>A.E(A.bu(void 0)))
t($,"f9","d5",()=>A.E(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"f7","d3",()=>A.E(A.co(null)))
t($,"f6","d2",()=>A.E(function(){try{null.$method$}catch(s){return s.message}}()))
t($,"fb","d7",()=>A.E(A.co(void 0)))
t($,"fa","d6",()=>A.E(function(){try{(void 0).$method$}catch(s){return s.message}}()))
t($,"f0","cY",()=>{var s=new A.bd(new DataView(new ArrayBuffer(8)))
s.a2()
return s})})();(function nativeSupport(){!function(){var t=function(a){var n={}
n[a]=1
return Object.keys(hunkHelpers.convertToFastObject(n))[0]}
v.getIsolateTag=function(a){return t("___dart_"+a+v.isolateTag)}
var s="___dart_isolate_tags_"
var r=Object[s]||(Object[s]=Object.create(null))
var q="_ZxYxX"
for(var p=0;;p++){var o=t(q+"_"+p+"_")
if(!(o in r)){r[o]=1
v.isolateTag=o
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.N,SharedArrayBuffer:A.N,ArrayBufferView:A.ak,DataView:A.ah,Float32Array:A.aV,Float64Array:A.aW,Int16Array:A.aX,Int32Array:A.aY,Int8Array:A.aZ,Uint16Array:A.b_,Uint32Array:A.b0,Uint8ClampedArray:A.al,CanvasPixelArray:A.al,Uint8Array:A.b1})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.a4.$nativeSuperclassTag="ArrayBufferView"
A.at.$nativeSuperclassTag="ArrayBufferView"
A.au.$nativeSuperclassTag="ArrayBufferView"
A.ai.$nativeSuperclassTag="ArrayBufferView"
A.av.$nativeSuperclassTag="ArrayBufferView"
A.aw.$nativeSuperclassTag="ArrayBufferView"
A.aj.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var t=document.scripts
function onLoad(b){for(var r=0;r<t.length;++r){t[r].removeEventListener("load",onLoad,false)}a(b.target)}for(var s=0;s<t.length;++s){t[s].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var t=A.eR
if(typeof dartMainRunner==="function"){dartMainRunner(t,[])}else{t([])}})})()