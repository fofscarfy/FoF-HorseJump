#include <sourcemod>

#define COOLDOWN_TIME 0.5

public Plugin:myinfo = {
	name = "Horse Jumping",
	author = "Scarfy",
	description = "This is a crude implementation of horse jumping.",
	version = "0.1.0",
	url = "http://www.example.com/"
};

ConVar g_enabled;
ConVar g_jumpHeight;
float g_cooldown[MAXPLAYERS];

public void OnPluginStart() {
    g_enabled = CreateConVar("horsejump_enabled", "0", "Enables the plugin.");
    g_jumpHeight = CreateConVar("horsejump_height", "350.0", "Sets the jump force applied to the player.");

    HookConVarChange(g_enabled, OnEnableDisable);

    for (int i = 0; i < MAXPLAYERS; i++) g_cooldown[i] = 0.0;
}

public void OnEnableDisable(ConVar enabled, const char[] oldValue, const char[] newValue) {
    for (int i = 0; i < MAXPLAYERS; i++) g_cooldown[i] = 0.0;
}

public void OnClientPutInServer(int client) {
    g_cooldown[client] = 0.0;
}

public void OnClientDisconnect(int client) {
    g_cooldown[client] = 0.0;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], 
                            float angles[3], int &weapon, int &subtype, int &cmdnum, 
                            int &tickcount, int &seed, int mouse[2]) {
    if (!g_enabled.BoolValue) return Plugin_Continue;
    if (!(buttons & IN_JUMP)) return Plugin_Continue;
    if (g_cooldown[client] > GetGameTime()) return Plugin_Continue;
    if (!IsClientInGame(client)) return Plugin_Continue;
    if (!GetEntProp(client, Prop_Send, "m_bOnHorse")) return Plugin_Continue;
    if (GetEntPropEnt(client, Prop_Send, "m_hGroundEntity") == -1) return Plugin_Continue;

    float jumpVel[3] = {0.0, ...};
    jumpVel[2] = g_jumpHeight.FloatValue;
    SetEntPropVector(client, Prop_Data, "m_vecBaseVelocity", jumpVel);
    g_cooldown[client] = GetGameTime() + COOLDOWN_TIME;

    return Plugin_Changed;
}