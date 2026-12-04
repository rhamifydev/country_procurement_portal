 "use client";
import { createClient } from "@/lib/supabase/client";
import { useRouter } from "next/navigation";
export default function SignOut(){const router=useRouter();return <button className="btn secondary" onClick={async()=>{const supabase=createClient();await supabase.auth.signOut();router.push("/login");router.refresh();}}>Sign out</button>}