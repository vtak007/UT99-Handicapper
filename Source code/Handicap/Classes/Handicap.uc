//=============================================================================
// HandicapMutator
// Lets players voluntarily handicap themselves via console commands:
//
//   mutate handicap <0-99>            Reduce YOUR weapons' damage + knockback
//                                     to other players by that percentage.
//   mutate handicapincomingdmg <100+> Scale damage OTHER players deal to you
//                                     (100 = normal, 200 = double damage).
//   mutate handicap                   Print your current outgoing setting.
//   mutate handicapincomingdmg        Print your current incoming setting.
//   mutate handicapannounce <on|off>  (Admins only) Toggle public announcements.
//
// Settings persist across deaths and respawns, but are tied to the player's
// actor, so they are lost on disconnect/reconnect (and on map change).
// Self-damage (rocket jumps etc.) is never modified.
//=============================================================================
class HandicapMutator extends Mutator config(HandicapMutator);

// Server admin options (HandicapMutator.ini / UnrealTournament.ini section
// [HandicapMutator.HandicapMutator])
var() config bool bAnnounceHandicap;   // Tell everyone when a handicap is set/changed
var() config int  MaxIncomingPercent;  // Upper limit for handicapincomingdmg

// Per-player data. UT99 has no dynamic arrays, so use fixed slots keyed by
// the PlayerPawn actor. When a player disconnects their actor is destroyed,
// the reference becomes None, and the slot is automatically free again.
const MAX_SLOTS = 64;
var PlayerPawn HPlayer[64];
var int HOut[64];   // Outgoing handicap: 0..99 (% damage removed)
var int HIn[64];    // Incoming damage multiplier in %: 100..MaxIncomingPercent

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if ( MaxIncomingPercent < 100 )
		MaxIncomingPercent = 1000;

	// Needed so MutatorTakeDamage gets called.
	Level.Game.RegisterDamageMutator( Self );
}

//-----------------------------------------------------------------------------
// Slot helpers
//-----------------------------------------------------------------------------
function int FindSlot( PlayerPawn P )
{
	local int i;

	if ( P == None )
		return -1;

	for ( i = 0; i < MAX_SLOTS; i++ )
		if ( HPlayer[i] == P )
			return i;

	return -1;
}

function int GetOrCreateSlot( PlayerPawn P )
{
	local int i;

	i = FindSlot( P );
	if ( i >= 0 )
		return i;

	if ( P == None )
		return -1;

	for ( i = 0; i < MAX_SLOTS; i++ )
	{
		if ( HPlayer[i] == None || HPlayer[i].bDeleteMe )
		{
			HPlayer[i] = P;
			HOut[i] = 0;
			HIn[i] = 100;
			return i;
		}
	}
	return -1;
}

//-----------------------------------------------------------------------------
// Damage modification
//-----------------------------------------------------------------------------

// Scales an integer damage value; fractional remainders are rounded
// probabilistically so that fast-firing weapons still average the right
// damage (e.g. 7.4 damage = 7 most of the time, 8 sometimes).
function int ScaleDamage( int Dmg, float Mult )
{
	local float F;
	local int Whole;

	F = float(Dmg) * Mult;
	Whole = int(F);
	if ( FRand() < F - float(Whole) )
		Whole++;
	return Whole;
}

function MutatorTakeDamage( out int ActualDamage, Pawn Victim, Pawn InstigatedBy,
							out Vector HitLocation, out Vector Momentum, name DamageType )
{
	local int Slot;
	local float DmgMult;

	// Only touch damage dealt by one pawn to a *different* pawn.
	// Self-damage (rocket jumps, etc.) and world damage are left alone.
	if ( Victim != None && InstigatedBy != None && Victim != InstigatedBy )
	{
		DmgMult = 1.0;

		// Attacker's outgoing handicap: scales damage AND knockback.
		Slot = FindSlot( PlayerPawn(InstigatedBy) );
		if ( Slot >= 0 && HOut[Slot] > 0 )
		{
			DmgMult = DmgMult * float(100 - HOut[Slot]) / 100.0;
			Momentum = Momentum * (float(100 - HOut[Slot]) / 100.0);
		}

		// Victim's incoming handicap: scales damage only (never below 100%).
		Slot = FindSlot( PlayerPawn(Victim) );
		if ( Slot >= 0 && HIn[Slot] > 100 )
			DmgMult = DmgMult * float(HIn[Slot]) / 100.0;

		if ( DmgMult != 1.0 )
			ActualDamage = ScaleDamage( ActualDamage, DmgMult );
	}

	if ( NextDamageMutator != None )
		NextDamageMutator.MutatorTakeDamage( ActualDamage, Victim, InstigatedBy,
											 HitLocation, Momentum, DamageType );
}

//-----------------------------------------------------------------------------
// Console command handling
//-----------------------------------------------------------------------------
function Mutate( string MutateString, PlayerPawn Sender )
{
	local string Cmd, Arg;
	local int SpacePos;

	if ( Sender != None )
	{
		MutateString = TrimString( MutateString );
		SpacePos = InStr( MutateString, " " );
		if ( SpacePos >= 0 )
		{
			Cmd = Left( MutateString, SpacePos );
			Arg = TrimString( Mid( MutateString, SpacePos + 1 ) );
		}
		else
		{
			Cmd = MutateString;
			Arg = "";
		}

		Cmd = Caps( Cmd );
		if ( Cmd == "HANDICAP" )
			HandleOutgoing( Sender, Arg );
		else if ( Cmd == "HANDICAPINCOMINGDMG" )
			HandleIncoming( Sender, Arg );
		else if ( Cmd == "HANDICAPANNOUNCE" )
			HandleAnnounce( Sender, Arg );
	}

	Super.Mutate( MutateString, Sender );
}

function HandleOutgoing( PlayerPawn Sender, string Arg )
{
	local int Slot, OldVal, NewVal;

	Slot = FindSlot( Sender );
	if ( Slot >= 0 )
		OldVal = HOut[Slot];
	else
		OldVal = 0;

	// No argument: just report.
	if ( Arg == "" )
	{
		Sender.ClientMessage( "Your outgoing damage handicap: " $ OldVal $ "% (your weapons deal "
							  $ (100 - OldVal) $ "% damage to other players)." );
		return;
	}

	if ( !IsNumeric( Arg ) )
	{
		Sender.ClientMessage( "Usage: mutate handicap <0-99>  (0 = no handicap)" );
		return;
	}

	NewVal = int( Arg );
	if ( NewVal < 0 || NewVal > 99 )
	{
		Sender.ClientMessage( "Handicap must be between 0 and 99." );
		return;
	}

	Slot = GetOrCreateSlot( Sender );
	if ( Slot < 0 )
	{
		Sender.ClientMessage( "Handicap slots are full; try again later." );
		return;
	}

	HOut[Slot] = NewVal;
	Sender.ClientMessage( "Outgoing damage handicap set to " $ NewVal $ "% (your weapons now deal "
						  $ (100 - NewVal) $ "% damage to other players)." );

	if ( NewVal != OldVal )
	{
		if ( NewVal == 0 )
			Announce( PlayerName(Sender) $ " removed their damage handicap." );
		else
			Announce( PlayerName(Sender) $ " is now handicapped: their weapons deal "
					  $ (100 - NewVal) $ "% damage." );
	}
}

function HandleIncoming( PlayerPawn Sender, string Arg )
{
	local int Slot, OldVal, NewVal;

	Slot = FindSlot( Sender );
	if ( Slot >= 0 )
		OldVal = HIn[Slot];
	else
		OldVal = 100;

	if ( Arg == "" )
	{
		Sender.ClientMessage( "Your incoming damage multiplier: " $ OldVal
							  $ "% (100 = normal)." );
		return;
	}

	if ( !IsNumeric( Arg ) )
	{
		Sender.ClientMessage( "Usage: mutate handicapincomingdmg <100-" $ MaxIncomingPercent
							  $ ">  (100 = normal damage)" );
		return;
	}

	NewVal = int( Arg );
	if ( NewVal < 100 || NewVal > MaxIncomingPercent )
	{
		Sender.ClientMessage( "Incoming damage must be between 100 and " $ MaxIncomingPercent $ "." );
		return;
	}

	Slot = GetOrCreateSlot( Sender );
	if ( Slot < 0 )
	{
		Sender.ClientMessage( "Handicap slots are full; try again later." );
		return;
	}

	HIn[Slot] = NewVal;
	Sender.ClientMessage( "Incoming damage multiplier set to " $ NewVal
						  $ "% (you now take " $ NewVal $ "% damage from other players)." );

	if ( NewVal != OldVal )
	{
		if ( NewVal == 100 )
			Announce( PlayerName(Sender) $ " reset their incoming damage to normal." );
		else
			Announce( PlayerName(Sender) $ " now takes " $ NewVal $ "% damage from other players." );
	}
}

// Admin-only runtime toggle for announcements.
function HandleAnnounce( PlayerPawn Sender, string Arg )
{
	local string A;

	A = Caps( Arg );

	if ( A == "" )
	{
		if ( bAnnounceHandicap )
			Sender.ClientMessage( "Handicap announcements are ON." );
		else
			Sender.ClientMessage( "Handicap announcements are OFF." );
		return;
	}

	if ( !Sender.bAdmin )
	{
		Sender.ClientMessage( "Only admins can change handicap announcements." );
		return;
	}

	if ( A == "ON" || A == "1" || A == "TRUE" )
		bAnnounceHandicap = True;
	else if ( A == "OFF" || A == "0" || A == "FALSE" )
		bAnnounceHandicap = False;
	else
	{
		Sender.ClientMessage( "Usage: mutate handicapannounce <on|off>" );
		return;
	}

	SaveConfig();
	if ( bAnnounceHandicap )
		Sender.ClientMessage( "Handicap announcements turned ON." );
	else
		Sender.ClientMessage( "Handicap announcements turned OFF." );
}

//-----------------------------------------------------------------------------
// Utilities
//-----------------------------------------------------------------------------
function string PlayerName( PlayerPawn P )
{
	if ( P.PlayerReplicationInfo != None )
		return P.PlayerReplicationInfo.PlayerName;
	return "A player";
}

// Sends a message to every player, but only if the admin enabled it.
function Announce( string Msg )
{
	local Pawn P;

	if ( !bAnnounceHandicap )
		return;

	for ( P = Level.PawnList; P != None; P = P.NextPawn )
		if ( P.IsA('PlayerPawn') )
			PlayerPawn(P).ClientMessage( Msg );
}

function string TrimString( string S )
{
	while ( Left( S, 1 ) == " " )
		S = Mid( S, 1 );
	while ( Len( S ) > 0 && Right( S, 1 ) == " " )
		S = Left( S, Len( S ) - 1 );
	return S;
}

// True if S is 1-5 characters, all digits (rejects negatives, decimals,
// and absurdly long numbers that could overflow an int).
function bool IsNumeric( string S )
{
	local int i, C;

	if ( Len( S ) < 1 || Len( S ) > 5 )
		return false;

	for ( i = 0; i < Len( S ); i++ )
	{
		C = Asc( Mid( S, i, 1 ) );
		if ( C < 48 || C > 57 )
			return false;
	}
	return true;
}

defaultproperties
{
	bAnnounceHandicap=False
	MaxIncomingPercent=1000
}