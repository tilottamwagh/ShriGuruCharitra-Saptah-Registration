import {NextResponse} from "next/server";
import {supabaseAdmin} from "@/lib/supabase-admin";
function authorized(req:Request){const expected=process.env.ADMIN_API_TOKEN;const supplied=req.headers.get("x-admin-token");return !!expected&&!!supplied&&supplied.length===expected.length&&Buffer.from(supplied).equals(Buffer.from(expected));}
export async function POST(req:Request){
 if(!authorized(req))return NextResponse.json({error:"Unauthorized"},{status:401});
 let body:{id?:string};try{body=await req.json()}catch{return NextResponse.json({error:"Invalid request"},{status:400});}
 if(!body.id)return NextResponse.json({error:"Registration ID required"},{status:400});
 const {data,error}=await supabaseAdmin.rpc("cancel_saptah_registration",{p_registration_id:body.id});
 if(error){console.error(error);return NextResponse.json({error:"नोंदणी रद्द करता आली नाही."},{status:500});}
 const result=Array.isArray(data)?data[0]:data;
 if(!result?.success)return NextResponse.json({error:result?.message??"नोंदणी रद्द करता आली नाही."},{status:400});
 return NextResponse.json({success:true,message:"नोंदणी रद्द झाली. जागा पुन्हा उपलब्ध झाली आहे."});
}
