#include maps\_utility;
#include common_scripts\utility; 
#include maps\_zombiemode_utility;

init()
{
    level thread debug_blocker_targets();
}

debug_blocker_targets()
{
   while ( true )
   {
        doors = GetEntArray( "zombie_door", "targetname" );
        for ( i = 0; i < doors.size; i++ )
        {
            if ( IsDefined( doors[i].target ) )
            {
                print3d( doors[i].origin + ( 0, 0, 39 ), doors[i].target, ( 1, 1, 1 ), 1, 0.8 );
            }
        }

        zombie_double_doors = GetEntArray( "zombie_double_door", "targetname" );
        for ( i = 0; i < zombie_double_doors.size; i++ )
        {
            if ( IsDefined( zombie_double_doors[i].target ) )
            {
                print3d( zombie_double_doors[i].origin + ( 0, 0, 39 ), zombie_double_doors[i].target, ( 1, 1, 1 ), 1, 0.8 );
            }
        }

        debris = GetEntArray( "zombie_debris", "targetname" );
        for ( i = 0; i < debris.size; i++ )
        {
            if ( IsDefined( debris[i].target ) )
            {
                print3d( debris[i].origin + ( 0, 0, 39 ), debris[i].target, ( 1, 1, 1 ), 1, 0.8 );
            }
        }

        wait 0.05;
   } 
}