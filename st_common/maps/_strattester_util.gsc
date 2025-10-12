#include maps\_utility;
#include common_scripts\utility; 
#include maps\_zombiemode_utility;
#include maps\_hud_util;

turn_on_power()
{
	host = get_players()[0];
	flag_wait( "all_players_connected" );

	wait 1;
	elec_trig = GetEnt( "use_master_switch", "targetname" );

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
    if ( level.script == "nazi_zombie_prototype")
    {
        return;
    }

    vending_triggers = GetEntArray( "zombie_vending", "targetname" );
    for ( i = 0; i < vending_triggers.size; i++ )
    {
        perk = vending_triggers[i].script_noteworthy;

        if ( level.script == "nazi_zombie_asylum" && perk == "specialty_quickrevive" ) continue;
        if ( level.script == "nazi_zombie_asylum" && perk == "specialty_fastreload" ) continue;

        if ( level.script == "nazi_zombie_sumpf" && perk == "specialty_quickrevive" ) continue;
        if ( level.script == "nazi_zombie_sumpf" && perk == "specialty_rof" ) continue;

        if ( level.script == "nazi_zombie_factory" && perk == "specialty_quickrevive" ) continue;

        vending_triggers[i] notify( "trigger", self );
    }
}

give_weapons()
{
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
		self GiveWeapon( "zombie_ppsh" );
		self GiveWeapon( "tesla_gun" );
		self SwitchToWeapon( "tesla_gun" );
	}
	else if ( level.script == "nazi_zombie_factory" )
	{	
		self TakeWeapon( "zombie_colt" );
        
        // stubbed on all maps except der riese
		self maps\_zombiemode_cymbal_monkey::player_give_cymbal_monkey();

		self GiveWeapon( "zombie_shotgun_upgraded" );
		self GiveWeapon( "zombie_thompson" );
		self SwitchToWeapon( "zombie_thompson" );
	}
}

get_current_zone()
{
    if ( level.script == "nazi_zombie_prototype" || level.script == "nazi_zombie_asylum" )
    {
        return "None";
    }

    zkeys = GetArrayKeys( level.zones );
    zone_name = "";

    if ( !IsDefined( zkeys ) )
    {
        return "None";
    }
    
    for ( i = 0; i < zkeys.size; i++ )
    {
        zone = zkeys[i];
        in_zone = maps\_zombiemode_zone_manager::player_in_zone( zone );

        if ( in_zone )
        {
            zone_name = zone;
            break;
        }
    }
    
    return zone_name;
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
        if ( level.script == "nazi_zombie_prototype" && debris[i].target == "upstairs_blocker" ) continue;
        if ( level.script == "nazi_zombie_prototype" && debris[i].target == "upstairs_blocker2" ) continue;

        if ( level.script == "nazi_zombie_asylum" && debris[i].target != "south_upstairs_blocker" ) continue;

        if ( level.script == "nazi_zombie_factory" && i == 1 ) continue; // thompson stairs debris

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
		for ( j = 0; j < chunks.size; j++ )
		{
			window thread maps\_zombiemode_blockers::remove_chunk( chunks[j], window );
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
				for( k = 0; k < window.barrier_chunks.size; k++ )
				{
					window.barrier_chunks[k] ConnectPaths(); 
				}
			}
		}

		wait_network_frame();	
	}
}

format_seconds( seconds )
{
	hours = int( seconds / 3600 );
	minutes = int( ( seconds - ( hours * 3600 ) ) / 60 );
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