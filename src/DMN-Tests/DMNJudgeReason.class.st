"
I tell why this project and the other engine give different values for one kind of expression, and which part of the standard, DMN 1.5, settles it.

	DMNJudgeReason all	""every reason there is""

Each method in the protocol 'reasons' of my class side makes one of us. It holds the reason as a text, and a block that says whether a DMNJudgeDifference is of this kind. A difference that no reason fits may be a fault of this project.

A difference asks me only when a DMNJudgeStandard finds the value of this project right. So I say why the other engine is wrong, and I cannot hide a fault here.

Instance Variables
	selector: the method that made me, which names me
	text: the reason, with the place in the standard
	test: a block that takes a DMNJudgeDifference and answers a boolean
"
Class {
	#name : 'DMNJudgeReason',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'text',
		'test'
	],
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'accessing' }
DMNJudgeReason class >> all [

	^ ((self class methods select: [ :each | each protocolName = 'reasons' ]) sorted: [ :a :b | a selector <= b selector ]) collect: [
			  :each |
			  (each valueWithReceiver: self arguments: #(  ))
				  setSelector: each selector;
				  yourself ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> betweenThatDecides [

	^ self
		  text:
		  'Table 55 and Table 50: x between a and b is x >= a and x <= b. It is false when one part is false, also when the other part is null.'
		  test: [ :difference | difference mine = 'false' and: [ difference other = 'null' and: [ difference isA: FEELBetweenNode ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> callInFilter [

	^ self
		  text:
		  '10.3.2.5: the brackets after a list may use every name that is known around them. The other engine finds no function there, so that [0][item > abs(3) / -3] is empty.'
		  test: [ :difference |
				  (difference mine ~= 'null' and: [ #( '[]' 'null' '[null]' ) includes: difference other ]) and: [
						  difference hasFilterThat: [ :filter |
								  | calls |
								  calls := false.
								  filter condition allNodesDo: [ :each | (each isKindOf: FEELInvocationNode) ifTrue: [ calls := true ] ].
								  calls ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> comparisonOfKinds [

	^ self
		  text:
		  'Table 52: = and != have an answer for two values of the same kind only. A number and a list give null, also in the brackets of a filter.'
		  test: [ :difference |
				  difference mine = 'null' and: [
						  ((difference isA: FEELComparisonNode) and: [
							   (difference partValues collect: [ :each | each feelType class ] as: Set) size = 2 ]) or: [
								  difference hasFilterThat: [ :filter |
										  (filter condition isKindOf: FEELComparisonNode) and: [
											  filter condition children anySatisfy: [ :each | (difference valueOf: each) feelType isList ] ] ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> comparisonOfLists [

	^ self
		  text:
		  'Table 54 has an order for numbers, strings, and dates, times and durations. Lists have none, and comparing them gives null.'
		  test: [ :difference | difference expression includesSubstring: '[item >= item]' ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> comparisonWithoutOffset [

	^ self
		  text: 'Table 54: when one of two values has no time offset, it uses that of the other. The other engine has no answer.'
		  test: [ :difference | difference other = 'null' and: [ difference hasMixedOffsets ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> conditionAmongValues [

	^ self
		  text:
		  '7.3.2 and grammar rule 49: a test is true when its expression evaluates to true for the value. The other engine compares the value with true.'
		  test: [ :difference |
				  difference mine = 'true' and: [
					  difference other = 'false' and: [ difference expression matchesRegex: '.* in \(.*(instance of|=|<|>|\().*, .*\).*' ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> contextsWithOtherNames [

	^ self
		  text:
		  'Table 53: contexts are equal when they have the same names with equal values. The other engine takes a name that is missing for one with null.'
		  test: [ :difference |
				  difference mine = 'false' and: [
						  (difference isA: FEELComparisonNode) and: [
							  difference partValues allSatisfy: [ :each | each feelType structure isKindOf: FEELContextType ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> digitsOfModulo [

	^ self
		  text:
		  'Table 76 and 10.3.2.3.1: modulo is what stays after the division. This engine rounds the answer to 34 digits, the other one each step to it.'
		  test: [ :difference |
				  (difference expression includesSubstring: 'modulo(') and: [
					  difference differsOnlyInNumbers and: [ difference greatestDistance * (10 raisedTo: 12) <= 1 ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> duplicatesInUnion [

	^ self
		  text: 'Table 75: union gives no value twice. The other engine keeps a number twice when Java has it in two types.'
		  test: [ :difference | (difference isCallOf: #( 'union' 'distinct values' )) and: [ difference isSameWithoutDuplicates ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> durationWithoutSecond [

	^ self
		  text: 'Table 59: a duration of a part of a second is not zero, so that it can divide.'
		  test: [ :difference | difference other = 'null' and: [ difference hasFractionOfSecond ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> emptyRangeInLoop [

	^ self
		  text: '10.3.2.7: no number is in (10..10], so that a loop over it does nothing.'
		  test: [ :difference | difference mine = '[]' and: [ difference expression matchesRegex: '.*for .* in .*\.\..* return .*' ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> endOfRangeWithoutOrder [

	^ self
		  text:
		  '10.3.2.7: the end of a range is a number, a string, a date, a time, a date and time or a duration. The other engine makes a range without ends.'
		  test: [ :difference | difference isRange and: [ difference mine = 'null' ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> errorOfJava [

	^ self
		  text: '10.3.2.16: an expression gives a value or null. The other engine ends with an error of Java.'
		  test: [ :difference |
			  (difference other beginsWith: '!') and: [ (difference other = '!DateTimeException' and: [ difference hasMixedOffsets ]) not ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> filterOfAnswer [

	^ self
		  text:
		  'Grammar rule 2 and Table 68: brackets may stand after x instance of T. They filter its answer, a list with one boolean.'
		  test: [ :difference | difference hasFilterThat: [ :filter | filter target isKindOf: FEELInstanceOfNode ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> filterOfNull [

	^ self
		  text:
		  'Table 68 has a filter for a list and for a value that is not null. The other engine takes the list [null] instead of null.'
		  test: [ :difference |
			  (difference isFilter and: [ difference partValues first isNil ]) and: [ difference isSameWithNullFor: #( '[null]' '[]' ) ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> filterWithoutAnswer [

	^ self
		  text:
		  '10.3.2.5: a filter gives the list of the items for which its expression is true. Null is not true, so the list is empty.'
		  test: [ :difference | difference isFilter and: [ difference mine = '[]' and: [ difference other = 'null' ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> fractionBelowZero [

	^ self
		  text:
		  'Table 72 and 10.3.2.3.7: the text of a duration is that of its number of seconds, and one of -0.1 seconds is -PT0.1S. The other engine adds the fraction to the next whole second below.'
		  test: [ :difference |
				  (difference isCallOf: #( 'string' )) and: [
						  | value |
						  value := difference partValues last.
						  (FEELType daysDuration includes: value) and: [ value amount < 0 and: [ difference hasFractionOfSecond ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> fractionOfSecond [

	^ self
		  text:
		  'Table 59: a duration times a number is not rounded. The other engine keeps whole seconds only, also when it multiplies again.'
		  test: [ :difference |
				  difference hasDuration and: [
					  difference isSameWithoutFractionOfSecond or: [ difference hasFractionOfSecond and: [ difference differsOnlyInNumbers ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> indexWithFraction [

	^ self
		  text:
		  'Table 68: a number in the brackets after a list picks an element when it is an integer. The other engine drops the fraction.'
		  test: [ :difference |
				  difference hasFilterThat: [ :filter |
						  | index |
						  index := difference valueOf: filter condition.
						  (FEELType number includes: index) and: [ index isIntegral not ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> itemOfInnerFilter [

	^ self
		  text:
		  '10.3.2.5: in the brackets of a filter, item is an element of the list before these brackets, also in a filter inside of a filter.'
		  test: [ :difference |
				  (difference expression includesSubstring: 'item') and: [
						  difference hasFilterThat: [ :filter |
								  | filters |
								  filters := false.
								  filter condition allNodesDo: [ :each | (each isKindOf: FEELFilterNode) ifTrue: [ filters := true ] ].
								  filters ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> joinOfOthers [

	^ self
		  text: 'Table 74: string join takes a list of strings, and a context is none. The other engine gives an empty string.'
		  test: [ :difference |
		  (difference expression includesSubstring: 'string join(') and: [ difference isSameWithNullFor: #( '""' ) ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> joinWithNull [

	^ self
		  text: 'Table 75: union and concatenate take lists, and null is none. The other engine takes [null] instead.'
		  test: [ :difference |
			  difference mine = 'null' and: [
				  (difference isCallOf: #( 'union' 'concatenate' )) and: [ difference partValues includes: nil ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> leastWithoutOrder [

	^ self
		  text:
		  'Table 75 and Table 54: min and max take values that have an order, which booleans have not. The other engine gives the only value without a look at it.'
		  test: [ :difference | difference mine = 'null' and: [ difference isCallOf: #( 'min' 'max' ) ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> listAsArgument [

	^ self
		  text: '10.3.2.9.4: each argument is converted, so that [1] is 1 in sum(0.5, [1]). The other engine has no answer.'
		  test: [ :difference |
		  difference other = 'null' and: [ (difference isCallOf: #( 'sum' )) and: [ difference partValues size > 1 ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> listAsElement [

	^ self
		  text:
		  '10.3.2.9.4: the list [1] becomes 1 where a parameter asks for the type of 1. The element of list contains and index of has any type.'
		  test: [ :difference |
		  (difference isCallOf: #( 'list contains' 'index of' )) and: [ difference partValues second feelType isList ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> listInBrackets [

	^ self
		  text:
		  'Grammar rule 49 and Table 55: x in (e) is x in e, which looks into the list when e has one. The other engine looks into [1, 2], but not into ([1, 2]).'
		  test: [ :difference |
				  (difference isMembership and: [ difference mine = 'true' and: [ difference other = 'false' ] ]) and: [
					  difference expression includesSubstring: ' in (' ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> longDuration [

	^ self
		  text:
		  '10.3.2.3.7 and 10.3.2.3.8: a duration has no greatest number of seconds or months. The other engine goes beyond the range of its integers.'
		  test: [ :difference | difference hasLongDuration ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> membershipBesideOperator [

	^ self
		  text:
		  '10.3.1.2: operators group from the left, so that x in (1, 2) = y compares the answer of in with y, and in binds more than and and or. The other engine takes all that follows as the list of in.'
		  test: [ :difference | difference hasMembershipBesideOperator ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> membershipInNull [

	^ self
		  text: 'Table 55 and Table 53: x in y stands for x = y when y is no list. Null is equal to null, and to no other value.'
		  test: [ :difference |
				  difference isMembership and: [
					  difference other = 'null' and: [ difference mine ~= 'null' and: [ difference partValues second isNil ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> membershipWithoutAnswer [

	^ self
		  text:
		  'Table 55 and Table 50: x in (a, b) is x in a or x in b, and x between a and b is x >= a and x <= b. A comparison with null, or of two types, gives null, and so do the or and the and when no other part decides.'
		  test: [ :difference |
				  (difference isMembership or: [ difference isA: FEELBetweenNode ]) and: [
					  (difference isSameWithNullFor: #( 'false' )) or: [ difference mine = 'null' and: [ difference hasNullPart ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> nameAfterEmptyLoop [

	^ self
		  text:
		  '10.3.2.11.1: a name inside of a context or a loop is found there. The other engine loses it after a loop over an empty list.'
		  test: [ :difference | (difference other includesSubstring: 'null') and: [ difference hasEmptyLoop ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> nullInTypedList [

	^ self
		  text: '10.3.2.9.2: Null conforms to every type, so that [1, null] is a list of numbers.'
		  test: [ :difference | difference mine = 'true' and: [ difference expression includesSubstring: 'instance of list<number>' ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> orderOfEntries [

	^ self
		  text: '10.3.2.6: the entries of a context are only partially ordered. This project keeps the order of the text.'
		  test: [ :difference | difference hasEntriesInOtherOrder ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> orderOfInstanceOf [

	^ self
		  text:
		  'Grammar rule 2 and 10.3.1.2: instance of binds more than the operators, so that a + b instance of T adds a to a boolean, which gives null. The other engine adds first.'
		  test: [ :difference | difference isOnInstanceOf ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> pointsBeforeFraction [

	^ self
		  text:
		  'Grammar rules 8, 16 and 35: the two points of a range may stand before a number such as .25. The other engine cannot read it.'
		  test: [ :difference | difference expression includesSubstring: '...' ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> quantifiedOverNull [

	^ self
		  text:
		  'Table 49 and Table 50: some and every stand for or and and. Over null, or with a part that is null, the answer is null.'
		  test: [ :difference | difference mine = 'null' and: [ difference isQuantified ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> rangeFunctionWithoutEnd [

	^ self
		  text:
		  'Table 78 gives the formula of each function on ranges, and Table 50 the answer of and and or when an end is undefined, as in (< 10), or when two values have no order.'
		  test: [ :difference |
				  (difference isCallOf:
					   #( 'before' 'after' 'meets' 'met by' 'overlaps' 'overlaps before' 'overlaps after' 'finishes' 'finished by' 'includes'
					      'during' 'starts' 'started by' 'coincides' )) and: [ difference hasRangeWithoutEnd or: [ difference mine = 'null' ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> rangeInRange [

	^ self
		  text: 'Table 55 and Table 53: x in y stands for x = y too, and two ranges with the same ends are equal.'
		  test: [ :difference |
			  (difference isMembership and: [ difference mine = 'true' ]) and: [ FEELType range includes: difference partValues first ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> sameNull [

	^ self
		  text: 'Table 77: is says whether two values are the same element of the domain, and null is one element.'
		  test: [ :difference |
				  difference mine = 'true' and: [
						  ((difference isCallOf: #( 'is' )) and: [ difference partValues allSatisfy: [ :each | each isNil ] ]) or: [
							  difference isQuantified and: [ difference expression includesSubstring: ' is(' ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> sortWithoutAnswer [

	^ self
		  text:
		  'Table 80: the function of sort has a boolean for every pair of elements. A comparison with null, or of two types, gives null.'
		  test: [ :difference | difference mine = 'null' and: [ difference isCallOf: #( 'sort' ) ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> subtractionWithoutOffset [

	^ self
		  text:
		  'Table 57: the difference of two times counts the seconds since midnight (10.3.2.3.4), and has no condition on offsets. The other engine ends with an error of Java.'
		  test: [ :difference | difference other = '!DateTimeException' and: [ difference hasMixedOffsets ] ]
]

{ #category : 'instance creation' }
DMNJudgeReason class >> text: aString test: aBlock [

	^ self new
		  setText: aString test: aBlock;
		  yourself
]

{ #category : 'reasons' }
DMNJudgeReason class >> textAsNumber [

	^ self
		  text: '10.3.2.9.4: no conversion makes a number of a string. The other engine reads the string of mode as a number.'
		  test: [ :difference |
			  difference mine = 'null' and: [ (difference isCallOf: #( 'mode' )) and: [ difference partValues first isString ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> textOfNumbersAndLists [

	^ self
		  text:
		  'Table 72: the standard does not say how string() writes a value. The test kit has no space after the bracket of a list, and quotes around a string in a list. Zeros at the end do not change a number (10.3.2.3.1).'
		  test: [ :difference | (difference expression includesSubstring: 'string(') and: [ difference hasSameTextWithoutLayout ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> timeAndMonths [

	^ self text: 'Table 57 adds a duration of days and time to a time, and none of years and months.' test: [ :difference |
			  difference mine = 'null' and: [
					  difference isArithmetic and: [
							  (difference partValues collect: [ :each | each feelType ]) asSet = {
								  FEELType time.
								  FEELType monthsDuration } asSet ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> timeInZone [

	^ self
		  text:
		  '10.3.2.3.4 and Table 54: times are compared by their distance from midnight in UTC, so that 12:00:00+02:00 is before 11:44:00Z. The other engine says that it is not.'
		  test: [ :difference |
				  (#( 'true' 'false' ) includes: difference other) and: [
					  (difference isA: FEELComparisonNode) and: [ difference partValues allSatisfy: [ :each | FEELType time includes: each ] ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> timeOfDateAndTime [

	^ self
		  text: 'Table 72: the second argument of date and time is a time. 10.3.2.9.4 has no conversion from a date and time.'
		  test: [ :difference |
				  difference mine = 'null' and: [
					  (difference isCallOf: #( 'date and time' )) and: [ difference partValues last feelType = FEELType dateAndTime ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> timeOfTime [

	^ self text: 'Table 72: time takes a time too. The other engine has no answer.' test: [ :difference |
		  difference other = 'null' and: [
			  (difference isCallOf: #( 'time' )) and: [ difference partValues first feelType = FEELType time ] ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> yearsOfDuration [

	^ self
		  text:
		  '10.3.2.3.8: a duration of months is kept so that its years and months are as few as can be: two times P1Y6M has 3 years. The other engine keeps 36 months.'
		  test: [ :difference | (difference hasPathTo: #( 'years' 'months' )) and: [ difference differsOnlyInNumbers ] ]
]

{ #category : 'reasons' }
DMNJudgeReason class >> zeroWithExponent [

	^ self
		  text:
		  'Table 72: number reads what grammar rule 37 writes, and 0E+1 is one of them. The other engine writes it, but does not read it.'
		  test: [ :difference | difference mine = '0' and: [ difference other = 'null' and: [ difference isCallOf: #( 'number' ) ] ] ]
]

{ #category : 'testing' }
DMNJudgeReason >> explains: aDifference [

	^ test value: aDifference
]

{ #category : 'printing' }
DMNJudgeReason >> printOn: aStream [

	aStream << selector << ': ' << text
]

{ #category : 'accessing' }
DMNJudgeReason >> selector [

	^ selector
]

{ #category : 'initialization' }
DMNJudgeReason >> setSelector: aSymbol [

	selector := aSymbol
]

{ #category : 'initialization' }
DMNJudgeReason >> setText: aString test: aBlock [

	text := aString.
	test := aBlock
]

{ #category : 'accessing' }
DMNJudgeReason >> text [

	^ text
]
