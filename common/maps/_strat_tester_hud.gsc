#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;

game_timer_hud()
{
	level endon( "intermission" );
	flag_wait( "all_players_connected" );

	level.game_time = 0;
	wait 1.5;

	while ( true )
	{
		level.game_time++;
		SetDvar( "st_game_timer_value", maps\_strat_tester_util::format_seconds( level.game_time ) );
		wait 1;
	}
}

round_timer_hud()
{
	level endon( "intermission" );
	flag_wait( "all_players_connected" );
	level thread round_timer_pause();

	level.round_time = 0;

	while ( true )
	{
		level waittill( "start_of_round" );

		while ( true )
		{
			if ( level.round_timer_paused == false )
			{
				level.round_time = ( Int( GetTime() / 1000 ) - level.current_round_start_time ) - 1;
				SetDvar( "st_round_timer_value", maps\_strat_tester_util::format_seconds( level.round_time ) );
			}

			wait 0.5;
		}
	}
}

round_timer_pause()
{
	level endon( "intermission" );
	level.round_timer_paused = false;

	while ( true )
	{
		level waittill( "end_of_round" );
		level.round_timer_paused = true;

		level waittill( "start_of_round" );
		level.round_timer_paused = false;

		wait 0.05;
	}
}

remaining_hud()
{
	level endon( "intermission" );
	flag_wait( "all_players_connected" );

	// get the zombie count and set the hud dvar
	while ( true )
	{
		wait_network_frame();
		zombies = level.zombie_total + get_enemy_count();
		SetDvar( "st_remaining_hud_value", zombies );
		wait 0.25;
	}
}

sph_hud()
{
	level endon( "intermission" );
	flag_wait( "all_players_connected" );

	while ( true )
	{
		level waittill( "start_of_round" );

		while ( true )
		{
			zombies_thus_far = level.global_zombies_killed_round;
			hordes = zombies_thus_far / 24;
			current_time = Int( GetTime() / 1000 ) - level.current_round_start_time;

			if ( level.zombie_total + get_enemy_count() == 0 )
			{
				current_time = level.current_round_end_time - level.current_round_start_time;
			}

			if ( hordes <= 0 )
			{
				SetDvar( "st_sph_hud_value", "0" );
			}
			else
			{
				level.round_seconds_per_horde = Int( current_time / hordes * 100 ) / 100;
				SetDvar( "st_sph_hud_value", level.round_seconds_per_horde );
			}

			wait 1;
		}
	}
}

zone_hud()
{
	level endon( "intermission" );
	flag_wait( "all_players_connected" );

	while ( true )
	{
		wait_network_frame();
		zone = self maps\_strat_tester_util::get_current_zone();
		SetDvar( "st_zone_hud_value", zone );

		wait 0.25;
	}
}

health_bar_hud()
{
	self endon( "death" );
	self endon( "disconnect" );

	health_bar_width_max = 110;

	while ( true )
	{
		health_ratio = self.health / self.maxhealth;

		self SetClientDvar( "st_hud_health_bar_value", self.health );
		self SetClientDvar( "st_hud_health_bar_width", health_bar_width_max * health_ratio );

		wait 0.05;
	}
}