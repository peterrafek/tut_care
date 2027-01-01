sealed class CounterofferIntent {}

/// (+) on the new offer: +1 EGP.
class IncreaseCounterofferIntent extends CounterofferIntent {}

/// (−) on the new offer: −1 EGP, never below 0.
class DecreaseCounterofferIntent extends CounterofferIntent {}
