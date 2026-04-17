#include maps\_utility;
#include common_scripts\utility; 
#include maps\_zombiemode_utility;

turn_on_power()
{
    level endon( "intermission" );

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
    if ( level.script == "nazi_zombie_factory" )
    {
        level thread open_pap();
    }
}

open_pap()
{
    level endon( "intermission" );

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
    level endon( "intermission" );
    self endon( "disconnect" );

    // verruckt has different perk setups between sides
    if ( level.script == "nazi_zombie_asylum" )
    {
        self give_perk( "specialty_armorvest" );

        if ( GetDvar( "st_spawn_location" ) == "jugg_side" )
        {
            self give_perk( "specialty_rof" );
        }
        else
        {
            self give_perk( "specialty_fastreload" );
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
    level endon( "intermission" );
    self endon( "disconnect" );

    if ( level.script == "nazi_zombie_prototype" )
    {
        self TakeWeapon( "zombie_colt" );

        self GiveWeapon( "thompson" );
        self GiveWeapon( "m2_flamethrower_zombie" );
        self SwitchToWeapon( "m2_flamethrower_zombie" );
    }
    else if ( level.script == "nazi_zombie_asylum" )
    {
        self TakeWeapon( "zombie_colt");

        spawn_location = GetDvar( "st_spawn_location" );
        if ( spawn_location == "jugg_side" )
        {
            self GiveWeapon( "mp40" );
        }
        else
        {
            self GiveWeapon( "thompson" );
        }
        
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
    level endon( "intermission" );
    self endon( "disconnect" );

    if ( level.script == "nazi_zombie_prototype" || level.script == "nazi_zombie_asylum" )
    {
        return "None";
    }

    if ( !IsDefined( level.zones ) )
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

    return localize_zone( to_upper( current_zone ) );
}

localize_zone( zone_name )
{
    if ( zone_name == "" )
    {
        return "None";
    }

    if ( zone_name == "RECEIVER_ZONE" )             return "Mainframe";
    if ( zone_name == "OUTSIDE_WEST_ZONE" )         return "Outside Warehouse";
    if ( zone_name == "OUTSIDE_EAST_ZONE" )         return "Outside Laboratory";
    if ( zone_name == "OUTSIDE_SOUTH_ZONE" )        return "Courtyard";
    if ( zone_name == "WNUEN_ZONE" )                return "Laboratory";
    if ( zone_name == "WNUEN_BRIDGE_ZONE" )         return "Bridge Laboratory Side";
    if ( zone_name == "BRIDGE_ZONE" )               return "Bridge Warehouse Side";
    if ( zone_name == "TP_EAST_ZONE" )              return "Teleporter A";
    if ( zone_name == "TP_WEST_ZONE" )              return "Teleporter B";
    if ( zone_name == "TP_SOUTH_ZONE" )             return "Teleporter C";
    if ( zone_name == "WAREHOUSE_TOP_ZONE" )        return "Upper Warehouse";
    if ( zone_name == "WAREHOUSE_BOTTOM_ZONE" )     return "Warehouse";

    return zone_name; // zone name as the fallback
}

to_upper(text)
{
    new_text = "";

    for ( i = 0; i < text.size; i++ )
    {
        char = text[i];

        if ( char == "a" ) char = "A";
        else if ( char == "b" ) char = "B";
        else if ( char == "c" ) char = "C";
        else if ( char == "d" ) char = "D";
        else if ( char == "e" ) char = "E";
        else if ( char == "f" ) char = "F";
        else if ( char == "g" ) char = "G";
        else if ( char == "h" ) char = "H";
        else if ( char == "i" ) char = "I";
        else if ( char == "j" ) char = "J";
        else if ( char == "k" ) char = "K";
        else if ( char == "l" ) char = "L";
        else if ( char == "m" ) char = "M";
        else if ( char == "n" ) char = "N";
        else if ( char == "o" ) char = "O";
        else if ( char == "p" ) char = "P";
        else if ( char == "q" ) char = "Q";
        else if ( char == "r" ) char = "R";
        else if ( char == "s" ) char = "S";
        else if ( char == "t" ) char = "T";
        else if ( char == "u" ) char = "U";
        else if ( char == "v" ) char = "V";
        else if ( char == "w" ) char = "W";
        else if ( char == "x" ) char = "X";
        else if ( char == "y" ) char = "Y";
        else if ( char == "z" ) char = "Z";

        new_text += char;
    }

    return new_text;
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
    spawn_location = GetDvar( "st_spawn_location" );
    is_jugg_side = spawn_location == "jugg_side";
    is_quick_side = spawn_location == "quick_side";

    doors = GetEntArray( "zombie_door", "targetname" );
    for ( i = 0; i < doors.size; i++ )
    {
        if ( !IsDefined( doors[i].target ) )
        {
            continue;
        }

        door_target = doors[i].target;
        
        // handle specific sides on verruckt
        if ( level.script == "nazi_zombie_asylum" )
        {
            if ( is_jugg_side && door_target == "auto50" ) continue;
            if ( is_jugg_side && door_target == "auto76" ) continue;
            if ( is_jugg_side && door_target == "auto91" ) continue;
            if ( is_jugg_side && door_target == "auto143" ) continue;
            if ( is_jugg_side && door_target == "auto228" ) continue;
            
            // quick revive side
            if ( is_quick_side && door_target == "auto172" ) continue;
            if ( is_quick_side && door_target == "auto134" ) continue;
        }

        doors[i] notify( "trigger", self, true );
        wait 0.05;
    }

    // verruckt gets mad if you do this
    if ( level.script != "nazi_zombie_asylum" )
    {
        zombie_double_doors = GetEntArray( "zombie_double_door", "targetname" );
        for ( i = 0; i < zombie_double_doors.size; i++ )
        {
            zombie_double_doors[i] notify( "trigger", self, true );
            wait 0.05;
        }
    }

    debris = GetEntArray( "zombie_debris", "targetname" );
    for ( i = 0; i < debris.size; i++ )
    {
        if ( !IsDefined( debris[i].target ) )
        {
            continue;
        }

        debris_target = debris[i].target;

        // both nacht stairs
        if ( level.script == "nazi_zombie_prototype" && debris_target == "upstairs_blocker" ) continue;
        if ( level.script == "nazi_zombie_prototype" && debris_target == "upstairs_blocker2" ) continue;

        // riese thompson stairs
        if ( level.script == "nazi_zombie_factory" && i == 1 ) continue;

        // handle specific sides on verruckt
        if ( level.script == "nazi_zombie_asylum" && is_jugg_side && debris_target == "north_upstairs_blocker" ) continue;
        if ( level.script == "nazi_zombie_asylum" && is_quick_side && debris_target == "south_upstairs_blocker" ) continue;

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

init_dvar( dvar, value, watch )
{
	if ( GetDvar( dvar ) == "" )
	{
		SetDvar( dvar, value );
	}

	if ( IsDefined( watch ) && watch == true )
	{
		level thread watch_dvar( dvar );
	}
}

watch_dvar( dvar )
{
	level endon( "intermission" );

	value = GetDvar( dvar );
	while ( true )
	{
		wait 0.05;

		if ( value == GetDvar( dvar ) )
		{
			continue;
		}

		level notify( dvar + "_changed" );
		value = GetDvar( dvar );
	}
}

sumpf_calculate_dog_health()
{
    if ( level.round_number >= 5 )
    {
        level.dog_health = 350;
        level.dog_round_count = 1;
    }
    else if ( level.round_number >= 10 )
    {
        level.dog_health = 700;
        level.dog_round_count = 2;
    }
    else if ( level.round_number >= 15 )
    {
        level.dog_health = 1000;
        level.dog_round_count = 3;
    }
    else if ( level.round_number >= 20 )
    {
        level.dog_health = 1250;
        level.dog_round_count = 4;
    }
    else if ( level.round_number >= 25 )
    {
        level.dog_health = 1250;
        level.dog_round_count = 5;
    }

    if ( level.dog_health > 1250 )
    {
        level.dog_health = 1250;
    }
}

factory_calculate_dog_health()
{
    if ( level.round_number >= 5 )
    {
        level.dog_health = 400;
        level.dog_round_count = 1;
    }
    else if ( level.round_number >= 10 )
    {
        level.dog_health = 900;
        level.dog_round_count = 2;
    }
    else if ( level.round_number >= 15 )
    {
        level.dog_health = 1300;
        level.dog_round_count = 3;
    }
    else if ( level.round_number >= 20 )
    {
        level.dog_health = 1600;
        level.dog_round_count = 4;
    }
    else if ( level.round_number >= 25 )
    {
        level.dog_health = 1600;
        level.dog_round_count = 5;
    }

    if ( level.dog_health > 1600 )
    {
        level.dog_health = 1600;
    }
}

calculate_zombie_health()
{
	level endon( "intermission" );
	
	level.zombie_health = level.zombie_vars[ "zombie_health_start" ];

	if ( GetDvar( "st_insta_kill" ) == "1" )
	{
		return;
	}

	for ( i = 2; i <= level.round_number; i++ )
	{
		if ( i >= 10 )
		{
			level.zombie_health += Int( level.zombie_health * level.zombie_vars[ "zombie_health_increase_percent" ] ); 
		}
		else
		{
			level.zombie_health = Int( level.zombie_health + level.zombie_vars[ "zombie_health_increase" ] ); 
		}
	}

	if ( level.zombie_health <= 0 )
	{
		level.zombie_health = level.zombie_vars[ "zombie_health_start" ]; 
	}
}

calculate_zombie_speed()
{
	level endon( "intermission" );

	level.zombie_vars[ "zombie_spawn_delay" ] = 2;
	level.zombie_move_speed = 1;

	for ( i = 1; i < level.round_number; i++ )
	{
		if ( level.zombie_vars[ "zombie_spawn_delay" ] > .08 )
		{
			level.zombie_vars[ "zombie_spawn_delay" ] = level.zombie_vars[ "zombie_spawn_delay" ] * .95;
		}			
		else if ( level.zombie_vars[ "zombie_spawn_delay" ] < .08 )
		{
			level.zombie_vars[ "zombie_spawn_delay" ] = .08;
		}

		level.zombie_move_speed = i * 8;
	}
}

round_pause( delay )
{
	level endon( "intermission" );

	if ( !IsDefined( delay ) )
	{
		delay = 30;
	}

	level.countdown_hud = NewHudElem();
	level.countdown_hud.horzAlign = "center";
	level.countdown_hud.vertAlign = "top";
	level.countdown_hud.color = ( 1, 1, 1 );
	level.countdown_hud.fontscale = 32;
	level.countdown_hud.alpha = 1;
	level.countdown_hud SetValue( delay );
	level.countdown_hud FadeOverTime( 2 );
	wait 2.0;

	level.countdown_hud.color = ( 0.21, 0, 0 );
	level.countdown_hud FadeOverTime( 3 );
	wait 3;

	while ( delay >= 1 )
	{
		wait 1;
		delay--;
		level.countdown_hud SetValue( delay );
	}

	level.countdown_hud FadeOverTime( 1 );
	level.countdown_hud.color = ( 1, 1, 1 );
	level.countdown_hud.alpha = 0;
	wait 1;

	level.countdown_hud destroy_hud();
}