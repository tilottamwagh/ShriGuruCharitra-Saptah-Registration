import { z } from "zod";
export const tenantSchema = z.enum(["akurdi", "bijalinagar", "ravet"]);
export const registrationSchema = z.object({
 tenant:tenantSchema,
 fullName:z.string().trim().min(2).max(120),
 mobileNumber:z.string().regex(/^[6-9][0-9]{9}$/),
 gender:z.enum(["महिला","पुरुष"]),
 address:z.enum(["आकुर्डी","बिजलीनगर","वाल्हेकर वाडी","चिंचवड","निगडी प्राधिकरण","पिंपरी","वाकड","मोशी","किवळे","रावेत","शिंदे वस्ती","इतर"]),
 customAddress:z.string().max(200).optional().default(""),
 parayanBatch:z.enum(["पहाटे ५:००","सकाळी ८:००","NA"]),
 praharSlot:z.enum(["08-09","09-10","10-11","11-12","12-13","13-14","14-15","15-16","16-17","17-18","18-19","19-20","NA"])
}).superRefine((v,c)=>{if(v.address==="इतर" && v.customAddress.trim().length<2)c.addIssue({code:"custom",path:["customAddress"],message:"पत्ता आवश्यक आहे"});});
