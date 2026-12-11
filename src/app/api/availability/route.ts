import {NextResponse} from "next/server";
import {supabaseAdmin} from "@/lib/supabase-admin";
import {PRAHAR_SLOTS} from "@/lib/slots";
export const dynamic="force-dynamic";
export async function GET(req:Request){
 const params=new URL(req.url).searchParams;
 const tenant=params.get("tenant");
 const gender=params.get("gender");
 if(!["akurdi","bijalinagar","ravet"].includes(tenant??""))return NextResponse.json({error:"Invalid tenant"},{status:400});
 if(gender!=="महिला"&&gender!=="पुरुष")return NextResponse.json({error:"Invalid gender"},{status:400});
 const {data,error}=await supabaseAdmin.rpc("get_prahar_availability",{p_tenant:tenant,p_gender:gender});
 if(error){console.error(error);return NextResponse.json({error:"उपलब्धता मिळाली नाही."},{status:500});}
 const rows=new Map((data??[]).map((r:any)=>[r.slot_key,r]));
 const slots=PRAHAR_SLOTS.map(([key,label,women,men])=>{const r=rows.get(key) as any;const confirmed=Number(r?.confirmed_count??0),capacity=Number(r?.capacity??14);return{key,label,time:gender==="महिला"?women:men,confirmed,capacity,remaining:Math.max(0,capacity-confirmed),full:confirmed>=capacity};});
 return NextResponse.json({slots},{headers:{"Cache-Control":"no-store"}});
}
