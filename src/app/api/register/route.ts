import {NextResponse} from "next/server";
import {supabaseAdmin} from "@/lib/supabase-admin";
import {registrationSchema} from "@/lib/validation";
export async function POST(req:Request){
 let body:unknown;try{body=await req.json()}catch{return NextResponse.json({error:"अवैध विनंती."},{status:400})}
 const parsed=registrationSchema.safeParse(body);if(!parsed.success)return NextResponse.json({error:"कृपया सर्व माहिती तपासा.",details:parsed.error.issues},{status:422});
 const v=parsed.data;
 const {data,error}=await supabaseAdmin.rpc("submit_saptah_registration",{p_tenant:v.tenant,p_full_name:v.fullName,p_mobile_number:v.mobileNumber,p_gender:v.gender,p_address:v.address,p_custom_address:v.address==="इतर"?v.customAddress:null,p_parayan_batch:v.parayanBatch,p_prahar_slot:v.praharSlot});
 if(error){console.error(error);return NextResponse.json({error:"नोंदणी करताना तांत्रिक अडचण आली."},{status:500})}
 const result=Array.isArray(data)?data[0]:data;if(!result?.success)return NextResponse.json({error:result?.message??"नोंदणी करता आली नाही.",code:result?.code},{status:result?.code==="SLOT_FULL"?409:400});
 return NextResponse.json({success:true,registrationNumber:result.registration_number,message:"आपली नोंदणी यशस्वीरीत्या पूर्ण झाली आहे."});
}
