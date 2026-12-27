"
I test the expressions of FEEL. The official kit tests every operator and function: I keep to what a user of the library sees, and to what the kit leaves out.
"
Class {
	#name : 'FEELExpressionTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELExpressionTest >> testARangeIsInNoOtherRange [

	self assert: '[1..3] in [1..3]' gives: true.
	self assert: '[1..3] in [0..5]' gives: nil
]

{ #category : 'tests' }
FEELExpressionTest >> testARepeatedHourKeepsItsOffset [
	"In Paris the hour from 02:00 to 03:00 came twice on this day. The sum is in the second one."

	self assert: '(@"2023-10-28T12:00:00@Europe/Paris" + duration("PT15H30M")) - @"2023-10-29T01:30:00Z"' gives: 0 seconds
]

{ #category : 'tests' }
FEELExpressionTest >> testASyntaxErrorNamesThePlace [

	| signalled |
	signalled := [
		             FEEL evaluate: '1 + * 2'.
		             nil ]
		             on: FEELSyntaxError
		             do: [ :error | error ].
	self assert: signalled position equals: 5.
	self assert: signalled messageText hasText: 'character 5'
]

{ #category : 'tests' }
FEELExpressionTest >> testATimeWithoutOffsetTakesThatOfTheOther [

	self assert: '@"10:00:00" < @"11:00:00+02:00"' gives: true.
	self assert: '@"10:00:00" = @"10:00:00+02:00"' gives: true.
	self assert: '@"12:00:00+02:00" < @"11:44:00Z"' gives: true
]

{ #category : 'tests' }
FEELExpressionTest >> testArithmetic [

	self assert: '1 + 2 * 3 ** 2' gives: 19.
	self assert: '-2 ** 2' gives: 4.
	self assert: '10 - 4 - 3' gives: 3.
	self assert: '"a" + "b"' gives: 'ab'
]

{ #category : 'tests' }
FEELExpressionTest >> testDatesAndDurations [

	self assert: '@"2024-01-31" + duration("P1M")' gives: (Date year: 2024 month: 2 day: 29).
	self assert: '(@"2024-03-01" - @"2024-02-28").days' gives: 2.
	self assert: 'string(@"2024-03-31T01:30:00@Europe/Paris" + duration("PT1H"))' gives: '2024-03-31T03:30:00@Europe/Paris'
]

{ #category : 'tests' }
FEELExpressionTest >> testDivisionByZeroHasAReason [

	self assertReasonOf: (FEEL expression: '1 / 0') hasText: 'zero'
]

{ #category : 'tests' }
FEELExpressionTest >> testDurationsOfAPartOfASecond [
	"A clock is compared in whole seconds, and a duration is not."

	#( '@"PT0.9S" > @"PT0.1S"' '@"PT0.5S" > @"PT0S"' '@"PT0.5S" != @"PT0S"' '-@"PT0.5S" != -@"PT1S"' '-@"PT0.5S" < @"PT0S"'
	   'max([@"PT0.1S", @"PT0.9S"]) = @"PT0.9S"' '@"PT0.5S" in (@"PT0S"..@"PT1S")' '@"PT1.0S" = @"PT1S"' 'not(@"10:00:00.5" > @"10:00:00")'
	   '@"10:00:00.5" = @"10:00:00"' '@"10:00:00.9" - @"10:00:00" > @"PT0S"' ) do: [ :each | self assert: each gives: true ]
]

{ #category : 'tests' }
FEELExpressionTest >> testEveryAndSome [

	self assert: 'every x in [1, 2, 3] satisfies x > 0' gives: true.
	self assert: 'some x in [1, 2], y in [2, 3] satisfies x > y' gives: false
]

{ #category : 'tests' }
FEELExpressionTest >> testFilterSeesTheMembersOfTheElement [

	self assert: '[{age: 3, name: "a"}, {age: 9, name: "b"}][age > 5].name' gives: #( 'b' )
]

{ #category : 'tests' }
FEELExpressionTest >> testForKnowsItsEarlierResults [

	self assert: 'for i in 0..5 return if i = 0 then 1 else i * partial[-1]' gives: #( 1 1 2 6 24 120 )
]

{ #category : 'tests' }
FEELExpressionTest >> testInStandsBesideOtherOperators [

	self assert: '1 in (1, 2) = true' gives: true.
	self assert: '4 in [1..3] or true' gives: true.
	self assert: '2 in ([1, 2, 3])[item > 1]' gives: true.
	self assert: '6 in (for x in [1, 2], y in [3] return x * y)' gives: true.
	self assert: '1 in ((]0..2]).start, 1)' gives: true
]

{ #category : 'tests' }
FEELExpressionTest >> testNullHasNoElements [

	self assert: 'null[1]' gives: nil.
	self assert: 'null[true]' gives: nil.
	self assert: '[1, 2, 3][null]' gives: #(  )
]

{ #category : 'tests' }
FEELExpressionTest >> testNumbersHave34Digits [

	self assert: (FEEL evaluate: 'string(1 / 3)') equals: '0.3333333333333333333333333333333333'.
	self assert: '0.1 + 0.2 = 0.3' gives: true
]

{ #category : 'tests' }
FEELExpressionTest >> testOpenAndClosedEnds [

	#( '[1..3]' #( true true ) '(1..3]' #( false true ) ']1..3]' #( false true ) '[1..3)' #( true false ) '[1..3[' #( true false )
	   '(1..3)' #( false false ) ) pairsDo: [ :range :expected |
			self assert: (FEEL does: 1 match: range) equals: expected first.
			self assert: (FEEL does: 3 match: range) equals: expected last ]
]

{ #category : 'tests' }
FEELExpressionTest >> testTheClockCanBeSet [

	| expression |
	expression := FEEL expression: 'today() - @"2024-12-24"'.
	expression now: (DateAndTime
			 year: 2024
			 month: 12
			 day: 25
			 hour: 10
			 minute: 0
			 second: 0
			 offset: 0 minutes).
	self assert: expression value equals: 1 day asFEELValue
]

{ #category : 'tests' }
FEELExpressionTest >> testTheProblemKeepsThePartOfTheText [

	| expression |
	expression := FEEL expression: 'if true then 1 + "a" else 2'.
	self assert: expression value equals: nil.
	self assert: expression problems size equals: 1.
	self assert: expression problems first part equals: '1 + "a"'
]

{ #category : 'tests' }
FEELExpressionTest >> testTheSignBelongsToTheNumber [

	self assert: '-2.5 instance of number' gives: true.
	self assert: '3 -2' gives: 1.
	self assert: '-(2) + 5' gives: 3
]

{ #category : 'tests' }
FEELExpressionTest >> testThreeWayLogic [

	self assert: 'false and null' gives: false.
	self assert: 'true and null' gives: nil.
	self assert: 'true or null' gives: true.
	self assert: 'false or null' gives: nil
]

{ #category : 'tests' }
FEELExpressionTest >> testUnaryTests [

	self assert: (FEEL does: 5 match: '[1..5]').
	self deny: (FEEL does: 5 match: '[1..5)').
	self assert: (FEEL does: 7 match: '[1..5], > 6').
	self deny: (FEEL does: 7 match: 'not(7, 8)').
	self assert: (FEEL does: 'x' match: '-').
	self assert: (FEEL does: 'abc' match: 'starts with(?, "a")')
]
