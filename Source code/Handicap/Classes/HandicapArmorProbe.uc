//=============================================================================
// HandicapArmorProbe
// Invisible, server-only "armor" that HandicapMutator keeps at the END of each
// player's inventory chain. It has the highest armor priority, so the stock
// Inventory.ReduceDamage calls it first on every hit. It absorbs nothing: it
// only records the damage before armor and each real armor's state, so the
// mutator can redo the armor step with handicapped damage (silent replay, see
// HandicapMutator.ReplayArmor).
//
// It must stay at the end of the chain: it is never replicated (clients don't
// have this package), so the owner's client sees a None link where it sits.
//=============================================================================
class HandicapArmorProbe extends Inventory;

const MAX_ARMORS = 8;

var bool      bPending;          // A hit was recorded and not yet used
var float     PendingTime;       // Level.TimeSeconds of that hit
var int       PreArmorDamage;    // Damage as it reached the armor step
var name      PendingType;       // Its damage type
var int       NumArmors;         // Real armors in the prioritized chain
var bool      bTooManyArmors;    // Chain longer than MAX_ARMORS: don't replay
var Inventory SavedArmor[8];
var int       SavedCharge[8];
var int       SavedAbsorption[8];

function BecomeItem()
{
	Super.BecomeItem();
	RemoteRole = ROLE_None;   // Never send to clients.
}

// Above any real armor, even one whose protection type matches (1000000).
function int ArmorPriority( name DamageType )
{
	return 2000000000;
}

// First in the armor chain: record the hit and pass the damage through untouched.
function int ArmorAbsorbDamage( int Damage, name DamageType, vector HitLocation )
{
	local Inventory A;

	bPending = true;
	PendingTime = Level.TimeSeconds;
	PreArmorDamage = Damage;
	PendingType = DamageType;
	NumArmors = 0;
	bTooManyArmors = false;

	for ( A = nextArmor; A != None; A = A.nextArmor )
	{
		if ( NumArmors >= MAX_ARMORS )
		{
			bTooManyArmors = true;
			break;
		}
		SavedArmor[NumArmors] = A;
		SavedCharge[NumArmors] = A.Charge;
		SavedAbsorption[NumArmors] = A.ArmorAbsorption;
		NumArmors++;
	}
	return Damage;
}

// Never leave a pickup behind.
function DropFrom( vector StartLocation )
{
	Destroy();
}

defaultproperties
{
	bIsAnArmor=True
	Charge=0
	ArmorAbsorption=0
	bHidden=True
	RemoteRole=ROLE_None
}
