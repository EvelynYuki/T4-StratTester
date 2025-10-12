#include maps\_utility;
#include common_scripts\utility; 
#include maps\_zombiemode_utility;

turn_on_power()
{
    level endon( "end_game" );

    host = get_players()[0];
    flag_wait( "all_players_connected" );

    wait 1;
    elec_trig = GetEnt( "use_master_switch", "targetname" );

    // the power trigger is different on other maps
    if ( !IsDefined( elec_trig ) )
    {
        elec_trig = GetEnt( "use_power_switch", "targetname" );
    }

    if ( IsDefined( elec_trig ) )
    {
        elec_trig notify( "trigger", host );
    }

    // on der riese, open up pack a punch
    if ( level.script == "nazi_zombie_prototype" )
    {
        level thread open_pap();
    }
}

open_pap()
{
    level endon( "end_game" );

    // link teleporters
    trigger = GetEnt( "trigger_teleport_core", "targetname" );
    wait 0.5;
    for ( i = 0; i < 3; i++ )
    {
        while ( level.is_cooldown )
        {
            wait 0.05;
        }

        level.teleporter_pad_trig[ i ] notify( "trigger" );
        wait 0.05;
        trigger notify( "trigger" );
    }
}

give_perks()
{
    level endon( "end_game" );
    self endon( "disconnect" );

    // verruckt has different perk setups between sides
    if ( level.script == "nazi_zombie_asylum" )
    {
        // quick side
        if ( GetDvar( "st_asylum_side" ) == "qs" )
        {
            self give_perk( "specialty_armorvest" );
            self give_perk( "specialty_fastreload" );
        }
        // jug side
        else
        {
            self give_perk( "specialty_armorvest" );
            self give_perk( "specialty_rof" );
        }
    }
    else if ( level.script == "nazi_zombie_sumpf" )
    {
        self give_perk( "specialty_armorvest" );
        self give_perk( "specialty_fastreload" );
    }
    else if ( level.script == "nazi_zombie_factory" )
    {
        self give_perk( "specialty_armorvest" );
        self give_perk( "specialty_fastreload" );
        self give_perk( "specialty_rof" );
    }
}

give_perk( perk )
{
    self SetPerk( perk );

    if ( perk == "specialty_armorvest" )
    {
        // handle the correct jug values on der riese
        if ( level.script == "nazi_zombie_factory" )
        {
            jug_health =        level.zombie_vars[ "zombie_perk_juggernaut_health" ];
            self.maxhealth =    jug_health;
            self.health =       jug_health;
        }
        else
        {
            self.maxhealth =    160;
            self.health =       160;
        }
    }

    self maps\_zombiemode_perks::perk_hud_create( perk );
    self thread maps\_zombiemode_perks::perk_think( perk );
}

give_weapons()
{
    level endon( "end_game" );
    self endon( "disconnect" );

    if ( level.script == "nazi_zombie_prototype" )
    {
        self TakeWeapon( "zombie_colt" );

        self GiveWeapon( "ray_gun" );
        self GiveWeapon( "m2_flamethrower_zombie" );

        self SwitchToWeapon( "m2_flamethrower_zombie" );
    }
    else if ( level.script == "nazi_zombie_asylum" )
    {
        self TakeWeapon( "zombie_colt");

        self GiveWeapon( "ray_gun");
        self GiveWeapon( "m2_flamethrower_zombie" );

        self SwitchToWeapon( "m2_flamethrower_zombie" );
    }
    else if ( level.script == "nazi_zombie_sumpf" )
    {
        self TakeWeapon( "zombie_colt" );

        self GiveWeapon( "zombie_mg42" );
        self GiveWeapon( "tesla_gun" );

        self SwitchToWeapon( "tesla_gun" );
    }
    else if ( level.script == "nazi_zombie_factory" )
    {	
        self TakeWeapon( "zombie_colt" );

        self maps\_zombiemode_cymbal_monkey::player_give_cymbal_monkey();
        self GiveWeapon( "zombie_shotgun_upgraded" );
        self GiveWeapon( "tesla_gun_upgraded" );

        self SwitchToWeapon( "tesla_gun_upgraded" );
    }
}

get_current_zone()
{
    level endon( "end_game" );
    self endon( "disconnect" );

    if ( level.script == "nazi_zombie_prototype" || level.script == "nazi_zombie_asylum" )
    {
        return "None";
    }

    zone_keys = GetArrayKeys( level.zones );
    current_zone = "";

    if ( !IsDefined( zone_keys ) )
    {
        return "None";
    }

    for ( i = 0; i < zone_keys.size; i++ )
    {
        zone_name = zone_keys[i];
        in_zone = self is_in_zone( zone_name );

        if ( in_zone )
        {
            current_zone = zone_name;
            break;
        }
    }

    return current_zone;
}

is_in_zone( zone_name )
{
	if ( !IsDefined( level.zones[ zone_name ] ) )
	{
		return false;
	}

	zone = level.zones[ zone_name ];
    for ( i = 0; i < zone.volumes.size; i++ )
    {
        if ( self IsTouching( zone.volumes[i] ) )
        {
            return true;
        }
    }

	return false;
}

open_doors()
{
    doors = GetEntArray( "zombie_door", "targetname" );
    for ( i = 0; i < doors.size; i++ )
    {
        doors[i] notify( "trigger", self, true );
        wait 0.05;
    }

    zombie_double_doors = GetEntArray( "zombie_double_door", "targetname" );
    for ( i = 0; i < zombie_double_doors.size; i++ )
    {
        zombie_double_doors[i] notify( "trigger", self, true );
        wait 0.05;
    }

    debris = GetEntArray( "zombie_debris", "targetname" );
    for ( i = 0; i < debris.size; i++ )
    {
        // both nacht stairs
        if ( level.script == "nazi_zombie_prototype" && debris[i].target == "upstairs_blocker" ) continue;
        if ( level.script == "nazi_zombie_prototype" && debris[i].target == "upstairs_blocker2" ) continue;

        // riese thompson stairs
        if ( level.script == "nazi_zombie_factory" && i == 1 ) continue;

        // handle both sides on verruckt
        if ( level.script == "nazi_zombie_asylum" )
        {
            // the old logic for now
            if ( debris[i].target != "south_upstairs_blocker" )
            {
                continue;
            }
        }

        debris[i] notify( "trigger", self, true );
        wait 0.05;
    }
}

break_all_barriers()
{
    window_boards = GetStructArray( "exterior_goal", "targetname" );
    for ( i = 0; i < window_boards.size; i++ )
    {
        thread clear_window( window_boards[i] );
        wait 0.05;
    }
}

clear_window( window )
{
    if ( !all_chunks_destroyed( window.barrier_chunks ) )
    {
        chunks = window.barrier_chunks;
        for ( i = 0; i < chunks.size; i++ )
        {
            window thread maps\_zombiemode_blockers::remove_chunk( chunks[i], window );
            wait_network_frame();
            wait 0.05;
        }

        if ( all_chunks_destroyed( window.barrier_chunks ) )
        {
            if ( IsDefined( window.clip ) )
            {
                window.clip ConnectPaths();
                wait 0.05; 
                window.clip disable_trigger();  
            }
            else
            {
                for ( i = 0; i < window.barrier_chunks.size; i++ )
                {
                    window.barrier_chunks[i] ConnectPaths(); 
                }
            }
        }

        wait_network_frame();
    }
}

format_seconds( seconds )
{
	hours = Int( seconds / 3600 );
	minutes = Int( ( seconds - ( hours * 3600 ) ) / 60 );
	seconds = seconds % 60;

	if ( seconds < 10 )
    {
		seconds = "0" + seconds;
	}

	if ( minutes < 10 && hours >= 1 )
    {
		minutes = "0" + minutes;
	}

	time = "";

	if ( hours > 0 )
    {
		time = hours + ":";
	}

	time += minutes + ":" + seconds;

	return time;
}

map_has_power()
{
    return level.script == "nazi_zombie_asylum" || level.script == "nazi_zombie_factory";
}

map_has_perks()
{
    return level.script != "nazi_zombie_prototype";
}