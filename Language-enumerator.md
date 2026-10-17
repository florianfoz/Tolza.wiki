> Use `enum` keyword to declare a enumerator

rust like enum (typed):
```
enum EInteractIssue {
  val ItemPickUp: (Item, isize),
  val Damage: isize,
  val EarnCoins: isize
  val None,
}
```
>Note: for untyped enum prefer the `flag` to keep performances

Enum usage
| type | syntax |
|-|-|
| access to a C like element | `EName::elem1` |
| access to a typed element | `EName::elem1` or `value as EName::elem1` |


# Match Enumerator
enums are linked to the match mechanism
```
enum Optional<T> {
  val Some: T,
  val None,
}

let result = 10.0 as Optional // type Optional<f32>

match result {
  ref i as Some => println("{i}")
  None => println("Failure")
}
```
