import {NextResponse} from "next/server";
import {supabaseAdmin} from "@/lib/supabase-admin";
function authorized(req:Request){const expected=process.env.ADMIN_API_TOKEN;const supplied=req.headers.get("x-admin-token");return !!expected&&!!supplied&&supplied.length===expected.length&&Buffer.from(supplied).equals(Buffer.from(expected));}
export async function GET(req:Request){
 if(!authorized(req))return NextResponse.json({error:"Unauthorized"},{status:401});
 const tenant=new URL(req.url).searchParams.get("tenant");
 let query=supabaseAdmin.from("datta_jayanti_registrations").select("*").order("created_at",{ascending:false}).limit(1000);
 if(tenant)query=query.eq("tenant",tenant);
 const {data,error}=await query;
 if(error){console.error(error);return NextResponse.json({error:"नोंदणी माहिती मिळाली नाही."},{status:500});}
 return NextResponse.json({registrations:data??[]},{headers:{"Cache-Control":"no-store"}});
}
