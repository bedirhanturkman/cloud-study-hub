import React, { useEffect, useState } from "react";
import {createRoot} from "react-dom/client";
import {signIn, signOut, currentAccount, apiAccessToken} from "./auth";
import "./style.css";

const origin = import.meta.env.VITE_API_URL;
const measurement = import.meta.env.VITE_GA4_ID;
if (/^G-[A-Z0-9]+$/.test(measurement)) {
  window.dataLayer = window.dataLayer || [];
  window.gtag = function(){ window.dataLayer.push(arguments); };
  window.gtag("js", new Date());
  window.gtag("config", measurement, {send_page_view:false, allow_google_signals:false});
  const script = document.createElement("script");
  script.async = true; script.src = "https://www.googletagmanager.com/gtag/js?id=" + measurement;
  document.head.appendChild(script);
}
async function api(path, method="GET", body) {
  if (!origin) throw Error("API endpoint is not configured.");
  const headers = {Authorization:"Bearer " + await apiAccessToken()};
  if (body) headers["Content-Type"]="application/json";
  const res=await fetch(origin.replace(/\/$/,"")+path,{method,headers,body:body && JSON.stringify(body)});
  if(!res.ok) throw Error((await res.json().catch(()=>({}))).error || "Request failed. Please try again.");
  return res.status===204 ? null : res.json();
}
async function list(path) {
  const items=[]; let cursor;
  do {
    const page=await api(path+(cursor?"?cursor="+encodeURIComponent(cursor):""));
    items.push(...page.items); cursor=page.cursor;
  } while(cursor);
  return items.sort((a,b)=>b.created.localeCompare(a.created));
}
function Dashboard(){
  const [account,user]=useState(null), [tasks,setTasks]=useState([]), [files,setFiles]=useState([]);
  const [busy,loading]=useState(false),[error,fail]=useState(""),[draft,edit]=useState("");
  const [editing,setEditing]=useState(null),[revision,revise]=useState(0);
  useEffect(()=>{currentAccount().then(user).catch(()=>fail("Could not initialize sign-in."));},[]);
  useEffect(()=>{
    if(!account)return;
    let live=true, timer;
    async function refresh(){
      try {
        const [t,f]=await Promise.all([list("/tasks"),list("/files")]);
        if(!live)return;
        setTasks(t);setFiles(f);
        if(f.some(x=>x.status==="pending")) timer=setTimeout(refresh,4000);
      }catch(e){if(live)fail(e.message);}
    }
    refresh();return ()=>{live=false;clearTimeout(timer);};
  },[account,revision]);
  async function run(fn){
    loading(true);fail("");
    try{await fn();revise(v=>v+1);}catch(e){fail(e.message || "Operation failed.");}finally{loading(false);}
  }
  const done=tasks.filter(t=>t.completed).length;
  function save(e){
    e.preventDefault();run(async()=>{
      await api(editing?"/tasks/"+editing:"/tasks",editing?"PATCH":"POST",{title:draft.trim()});
      if(!editing) window.gtag?.("event","create_task");
      setEditing(null);edit("");
    });
  }
  function removeFile(file){
    if(!window.confirm(`Permanently delete "${file.name}" and all its versions? This cannot be undone.`))return;
    run(async()=>{
      try{
        await api("/files/"+encodeURIComponent(file.id),"DELETE");
        setFiles(items=>items.filter(item=>item.id!==file.id));
      }catch{
        revise(v=>v+1);
        throw Error("Could not confirm deletion. If the file is still listed, please retry Delete.");
      }
    });
  }
  async function upload(file){
    if(!file)return;
    if(!["application/pdf","image/png","image/jpeg"].includes(file.type)||file.size>10485760||!file.size)throw Error("Choose a PDF, PNG or JPG up to 10 MiB.");
    const {upload}=await api("/files/uploads","POST",{name:file.name,type:file.type,size:file.size});
    const form=new FormData();Object.entries(upload.fields).forEach(([k,v])=>form.append(k,v));form.append("file",file);
    if(!(await fetch(upload.url,{method:"POST",body:form})).ok)throw Error("Upload failed. Please select the file again.");
    window.gtag?.("event","upload_file");
  }
  return <main><header><b>Cloud Study Hub</b>{account && <button disabled={busy} onClick={()=>run(async()=>{await signOut();user(null);setTasks([]);setFiles([]);edit("");setEditing(null);})}>Sign out</button>}</header>
    {error && <p role="alert">{error}</p>}{busy && <p role="status">Working…</p>}
    {!account ? <section className="hero"><h1>Your study space.</h1><p>Organize your tasks and keep study files together.</p><button className="primary" disabled={busy} onClick={()=>run(async()=>{await signIn();user(await currentAccount());})}>Sign in with Microsoft</button></section> :
    <><section className="hero"><h1>Study dashboard</h1><p>{done} of {tasks.length} tasks completed</p><progress value={done} max={tasks.length || 1}/></section>
    <div className="grid"><section><h2>Study tasks</h2><form onSubmit={save}><input aria-label="Task title" placeholder="What will you study?" value={draft} maxLength={160} required onChange={e=>edit(e.target.value)}/><button className="primary" disabled={busy || !draft.trim()}>{editing?"Save":"Add"}</button>{editing && <button type="button" onClick={()=>{edit("");setEditing(null);}}>Cancel</button>}</form>
    {!tasks.length && <p>No tasks yet.</p>}{tasks.map(t=><article key={t.id}><label><input type="checkbox" checked={t.completed} disabled={busy} onChange={()=>run(async()=>{await api("/tasks/"+t.id,"PATCH",{completed:!t.completed});if(!t.completed)window.gtag?.("event","complete_task");})}/><span className={t.completed?"done":""}>{t.title}</span></label><div><button disabled={busy} onClick={()=>{setEditing(t.id);edit(t.title);}}>Edit</button><button disabled={busy} onClick={()=>run(async()=>{await api("/tasks/"+t.id,"DELETE");if(editing===t.id){setEditing(null);edit("");}})}>Delete</button></div></article>)}</section>
    <section><h2>Study files</h2><label className="upload">Upload a study file<input type="file" disabled={busy} accept=".pdf,.png,.jpg,.jpeg" onChange={e=>{const file=e.target.files[0];e.target.value="";run(()=>upload(file));}}/></label><small>PDF, PNG or JPG · up to 10 MiB</small>{files.map(f=><article key={f.id}><div>{f.name}<small>{f.status}</small></div><div>{f.status==="ready" && <button disabled={busy} onClick={()=>run(async()=>{const {url}=await api("/files/"+f.id+"/download");window.location.assign(url);})}>Download</button>}<button disabled={busy} aria-label={"Delete "+f.name} onClick={()=>removeFile(f)}>Delete</button></div></article>)}</section></div></>}</main>;
}
createRoot(document.getElementById("root")).render(<Dashboard/>);
