list menu_main = [
    "-","DONE","0.05m",
"X+","Y+","Z+",
"-X-","-Y-","-Z"];  // Replace your current global list
string dialog1 = "\nAdjustment";
//list menu_main = ["+Z", "-Z", "0.01", "0.05"];
integer MenuChannel;
float Increment;
integer link;

//Sets / Updates the sit target moving the avatar on it if necessary.
UpdateSitTarget(integer linkNum , vector pos, rotation rot, float x, float y, float z)
{//Using this while the object is moving may give unpredictable results.
    llSitTarget(pos, rot);//Set the sit target
    key user = llAvatarOnSitTarget();
    if (user)//true if there is a user seated on the sit target; if so, update their position
    {
        vector size = llGetAgentSize(user);
        if (size)//This tests to make sure the user really exists.
        {
            //We need to make the position and rotation local to the current prim
            rotation localrot = ZERO_ROTATION;
            vector   localpos = ZERO_VECTOR;
            if (llGetLinkNumber() > 1)//only need the local rot if it's not the root.
            {
                localrot = llGetLocalRot();
                localpos = llGetLocalPos();
            }
            do
            {
                if (user == llGetLinkKey(linkNum))//just checking to make sure the index is valid.
                {
                    //<0.008906, -0.049831, 0.088967> are the coefficients for a parabolic curve that best fits real avatars. It is not a perfect fit.
                    //float fAdjust = ((((0.008906 * size.z) + -0.049831) * size.z) + 0.088967) * size.z;
                    float fAdjust = z;
                    llSetLinkPrimitiveParamsFast(linkNum,
                        [PRIM_POS_LOCAL, (pos + <0.0, 0.0, 0.4> - (llRot2Up(rot) * fAdjust)) * localrot + localpos,
                         PRIM_ROT_LOCAL, rot * localrot]);
                    jump end;//cheaper but a tad slower than return
                }
            } while(--linkNum);
        }
        else
        {//It is rare that the sit target will bork, but if it does happen, this can help to fix it.
            llUnSit(user);
        }
    }
    @end;
}//Written by Strife

default
{
    listen (integer channel, string name, key id, string message){
        if (message != "DONE"){        
            float increment = (float)message;
            list temp = llGetLinkPrimitiveParams(llGetNumberOfPrims(),[PRIM_POS_LOCAL,PRIM_ROT_LOCAL]);
            vector currPos = llList2Vector(temp,0);
            rotation currRot = llList2Rot(temp,1); 
            vector newPos = currPos + <0.0,0.0,increment>;
            UpdateSitTarget(LINK_THIS,newPos,currRot,0,0,increment);
            llDialog(id, dialog1,menu_main,MenuChannel);}    
        else{        // Remove your listen handle    }
        }
    }

    state_entry()
    {
        llSetText("sit on ledge",<1.0,1.0,1.0>,0.5);
        
        llSitTarget(<0.0, 0.0, 1.0>, llEuler2Rot(<0, 0, 180>*DEG_TO_RAD)); 
    }

    touch_start(integer total_number)
    {
        llSay(0, "Touched.");
        key id = llDetectedKey(0);
        llDialog(id, dialog1, menu_main, MenuChannel);
        llListen(MenuChannel, "", id, "");
    }
}
