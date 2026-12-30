export async function api(path, options={}) {
 const response=await fetch('/api'+path,{...options,headers:{'Content-Type':'application/json',...(options.headers||{})},credentials:'same-origin'});
 if(!response.ok){let message='Request failed';try{message=(await response.json()).error||message;}catch{}throw new Error(message);}
 return response.status===204?null:response.json();
}
