"
I hold the functions of the standard, one method for each. The pragma of a method gives the name, the parameters and the result. See FEELSignature.

	(FEELLibrary functionNamed: 'string length') valueWithArguments: #( 'abc' ) ""3""

A method signals a FEELFailure where the standard answers null.

Instance Variables
	run: the FEELRun, for its clock and its limits
	patterns: a Dictionary from a pattern and its flags to a FEELRegex, or nil when nobody asked for one
"
Class {
	#name : 'FEELLibrary',
	#superclass : 'Object',
	#instVars : [
		'run',
		'patterns'
	],
	#classInstVars : [
		'functions',
		'names'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'cleanup' }
FEELLibrary class >> cleanUp [
	"Read the pragmas again at the next call, after a change of my methods."

	functions := nil.
	names := nil
]

{ #category : 'private' }
FEELLibrary class >> collectFunctions [
	"The order of the pragmas is not the same in every version of Pharo."

	| signatures pragmas |
	signatures := OrderedDictionary new.
	pragmas := (Pragma allNamed: #feel:with:answers: in: self) sorted:
		           [ :each | each methodSelector ] ascending , [ :each | each argumentAt: 2 ] ascending.
	pragmas do: [ :each |
		(signatures at: (each argumentAt: 1) ifAbsentPut: [ OrderedCollection new ]) add: (FEELSignature pragma: each) ].
	^ signatures associations collect: [ :each | each key -> (self functionNamed: each key signatures: each value) ] as: Dictionary
]

{ #category : 'accessing' }
FEELLibrary class >> functionNamed: aName [
	"Answer nil when the standard has no such function."

	^ self functions at: aName ifAbsent: [ nil ]
]

{ #category : 'private' }
FEELLibrary class >> functionNamed: aName signatures: someSignatures [
	"The signature with the fewest parameters is tried first. Others keep their order."

	| sorted |
	sorted := someSignatures sorted: [ :a :b | a parameters size <= b parameters size ].
	^ (FEELBuiltin new
		   setName: aName
		   parameters: sorted last parameters
		   types: sorted last types
		   resultType: sorted last resultType) setSignatures: sorted asArray
]

{ #category : 'accessing' }
FEELLibrary class >> functions [
	"Answer the functions of the standard by their names."

	^ functions ifNil: [ functions := self collectFunctions ]
]

{ #category : 'accessing' }
FEELLibrary class >> names [
	"Answer the FEELNames that every expression can use."

	^ names ifNil: [ names := FEELNames new setTypes: (self functions collect: [ :each | each feelType ]) parent: nil ]
]

{ #category : 'instance creation' }
FEELLibrary class >> on: aFEELRun [

	^ self new setRun: aFEELRun
]

{ #category : 'number functions' }
FEELLibrary >> abs: aNumber [

	<feel: 'abs' with: 'n: number' answers: 'number'>
	^ aNumber abs
]

{ #category : 'number functions' }
FEELLibrary >> absOfDuration: aDuration [

	<feel: 'abs' with: 'n: duration' answers: 'days and time duration'>
	<feel: 'abs' with: 'n: years and months duration' answers: 'years and months duration'>
	^ aDuration abs
]

{ #category : 'private' }
FEELLibrary >> addable: aValue [
	"Only numbers and durations have a sum."

	^ ((FEELType number includes: aValue) or: [ aValue feelType isDuration ])
		  ifTrue: [ aValue ]
		  ifFalse: [ self refuse: (FEELType shortTextOf: aValue) , ' has no sum' ]
]

{ #category : 'list functions' }
FEELLibrary >> all: booleans [

	<feel: 'all' with: 'list...: booleans' answers: 'boolean'>
	(booleans includes: false) ifTrue: [ ^ false ].
	^ (booleans includes: nil) ifFalse: [ true ]
]

{ #category : 'range functions' }
FEELLibrary >> answer: aBoolean about: aValue and: another [

	^ aBoolean ifNil: [ self refuseOrderOf: aValue and: another ]
]

{ #category : 'list functions' }
FEELLibrary >> any: booleans [

	<feel: 'any' with: 'list...: booleans' answers: 'boolean'>
	(booleans includes: true) ifTrue: [ ^ true ].
	^ (booleans includes: nil) ifFalse: [ false ]
]

{ #category : 'list functions' }
FEELLibrary >> appendTo: aList all: someElements [

	<feel: 'append' with: 'list: list, item...: list' answers: 'list'>
	^ self found: aList , someElements
]

{ #category : 'private' }
FEELLibrary >> askFunction: aFunction with: aValue and: another [

	| answer |
	answer := aFunction
		          valueWithArguments: {
				          aValue.
				          another }
		          in: run.
	^ (FEELType boolean includes: answer)
		  ifTrue: [ answer ]
		  ifFalse: [ self refuse: aFunction title , ' answers no boolean' ]
]

{ #category : 'range functions' }
FEELLibrary >> both: aBoolean and: another [
	"The and of FEEL, where nil is no answer. An end that a range such as (< 10) does not have gives nil."

	(aBoolean == false or: [ another == false ]) ifTrue: [ ^ false ].
	^ aBoolean ifNotNil: [ another ]
]

{ #category : 'number functions' }
FEELLibrary >> ceiling: aNumber scale: scale [

	<feel: 'ceiling' with: 'n: number, scale: number?' answers: 'number'>
	^ self round: aNumber to: scale by: #ceiling
]

{ #category : 'private' }
FEELLibrary >> choose: aList by: aBlock [

	| best |
	self refuseNullIn: (self refuseEmpty: aList).
	run steps: aList size.
	best := aList first.
	aList do: [ :each | (self truthOf: (aBlock value: each value: best) with: each and: best) ifTrue: [ best := each ] ].
	^ best
]

{ #category : 'list functions' }
FEELLibrary >> concatenate: someLists [
	"Count before the new list is made: one large list may stand many times in the argument."

	<feel: 'concatenate' with: 'list...: lists' answers: 'list'>
	(self refuseNullIn: someLists) do: [ :each | run steps: each size ].
	^ Array streamContents: [ :stream | someLists do: [ :each | stream nextPutAll: each ] ]
]

{ #category : 'context functions' }
FEELLibrary >> contextOf: entries [

	<feel: 'context' with: 'entries: contexts' answers: 'context'>
	| context |
	context := OrderedDictionary new.
	(self refuseNullIn: entries) do: [ :each |
			| key |
			key := each at: 'key' ifAbsent: [ nil ].
			(FEELType string includes: key) ifFalse: [ self refuse: 'An entry needs a string as its key' ].
			(context includesKey: key) ifTrue: [ self refuse: 'Two entries have the key ' , key ].
			context at: key put: (each
					 at: 'value'
					 ifAbsent: [ self refuse: (String streamContents: [ :stream | stream << 'The entry ' << key << ' has no value' ]) ]) ].
	^ self found: context
]

{ #category : 'list functions' }
FEELLibrary >> count: aList [

	<feel: 'count' with: 'list: list' answers: 'number'>
	^ aList size
]

{ #category : 'conversion functions' }
FEELLibrary >> date: aDateAndTime andTime: aTime [
	"Of a date and time, only the date counts."

	<feel: 'date and time' with: 'date: date and time, time: time' answers: 'date and time'>
	^ FEELDateAndTime date: aDateAndTime asFEELDate time: aTime
]

{ #category : 'conversion functions' }
FEELLibrary >> dateAndTimeFrom: aString [

	<feel: 'date and time' with: 'from: string' answers: 'date and time'>
	^ (self readerOn: aString) dateAndTime
]

{ #category : 'conversion functions' }
FEELLibrary >> dateAndTimeFromTemporal: aDateAndTime [

	<feel: 'date and time' with: 'from: date and time' answers: 'date and time'>
	^ aDateAndTime
]

{ #category : 'conversion functions' }
FEELLibrary >> dateFrom: aString [

	<feel: 'date' with: 'from: string' answers: 'date'>
	^ (self readerOn: aString) date
]

{ #category : 'conversion functions' }
FEELLibrary >> dateFromTemporal: aDateAndTime [

	<feel: 'date' with: 'from: date and time' answers: 'date'>
	^ aDateAndTime asFEELDate
]

{ #category : 'conversion functions' }
FEELLibrary >> dateOfYear: year month: month day: day [

	<feel: 'date' with: 'year: number, month: number, day: number' answers: 'date'>
	^ FEELDate year: (self integerIn: year) month: (self integerIn: month) day: (self integerIn: day)
]

{ #category : 'date functions' }
FEELLibrary >> dayOfWeek: aDateAndTime [

	<feel: 'day of week' with: 'date: date and time' answers: 'string'>
	^ #( 'Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday' 'Saturday' 'Sunday' ) at: aDateAndTime asFEELDate dayOfWeek
]

{ #category : 'date functions' }
FEELLibrary >> dayOfYear: aDateAndTime [

	<feel: 'day of year' with: 'date: date and time' answers: 'number'>
	^ aDateAndTime asFEELDate dayOfYear
]

{ #category : 'number functions' }
FEELLibrary >> decimal: aNumber scale: scale [

	<feel: 'decimal' with: 'n: number, scale: number' answers: 'number'>
	^ self round: aNumber to: scale by: #halfEven
]

{ #category : 'list functions' }
FEELLibrary >> distinct: aList [

	<feel: 'distinct values' with: 'list: list' answers: 'list'>
	| found |
	found := OrderedCollection new.
	aList do: [ :each |
			run steps: found size.
			(found anySatisfy: [ :other | FEELType is: each sameAs: other ]) ifFalse: [ found add: each ] ].
	^ found asArray
]

{ #category : 'conversion functions' }
FEELLibrary >> durationFrom: aString [

	<feel: 'duration' with: 'from: string' answers: 'any'>
	^ (self readerOn: aString) duration
]

{ #category : 'range functions' }
FEELLibrary >> either: aBoolean or: another [

	(aBoolean == true or: [ another == true ]) ifTrue: [ ^ true ].
	^ aBoolean ifNotNil: [ another ]
]

{ #category : 'range functions' }
FEELLibrary >> end: first isNotAfter: second [

	^ self
		  either: (FEELType is: first end lessThan: second end)
		  or: (self both: (second endIncluded or: [ first endIncluded not ]) and: (FEELType is: first end equalTo: second end))
]

{ #category : 'range functions' }
FEELLibrary >> endOf: first isLike: second [

	^ self both: first endIncluded = second endIncluded and: (FEELType is: first end equalTo: second end)
]

{ #category : 'context functions' }
FEELLibrary >> entriesOf: aContext [

	<feel: 'get entries' with: 'm: context' answers: 'contexts'>
	^ self found: (aContext associations
			   collect: [ :each |
					   OrderedDictionary new
						   at: 'key' put: each key;
						   at: 'value' put: each value;
						   yourself ]
			   as: Array)
]

{ #category : 'number functions' }
FEELLibrary >> even: aNumber [

	<feel: 'even' with: 'number: number' answers: 'boolean'>
	^ (self refuseFractionIn: aNumber) even
]

{ #category : 'number functions' }
FEELLibrary >> exponential: aNumber [

	<feel: 'exp' with: 'number: number' answers: 'number'>
	^ aNumber exp
]

{ #category : 'list functions' }
FEELLibrary >> flatten: aList [

	<feel: 'flatten' with: 'list: list' answers: 'list'>
	^ Array streamContents: [ :stream | self flatten: aList on: stream ]
]

{ #category : 'private' }
FEELLibrary >> flatten: aList on: aStream [
	"Lists may share their parts, so each visit counts, also that of an empty list."

	run steps: aList size.
	run nested: [
			aList do: [ :each |
					each feelType isList
						ifTrue: [ self flatten: each on: aStream ]
						ifFalse: [ aStream nextPut: each ] ] ]
]

{ #category : 'number functions' }
FEELLibrary >> floor: aNumber scale: scale [

	<feel: 'floor' with: 'n: number, scale: number?' answers: 'number'>
	^ self round: aNumber to: scale by: #floor
]

{ #category : 'private' }
FEELLibrary >> found: aCollection [
	"Count the memory of a new list."

	run steps: aCollection size.
	^ aCollection
]

{ #category : 'list functions' }
FEELLibrary >> greatest: aList [

	<feel: 'max' with: 'list...: list' answers: 'any'>
	^ self choose: aList by: [ :each :best | FEELType is: best lessThan: each ]
]

{ #category : 'context functions' }
FEELLibrary >> in: aContext at: aKey put: aValue [

	<feel: 'context put' with: 'context: context, key: string, value: any' answers: 'context'>
	^ (self found: aContext copy)
		  at: (run read: aKey) put: aValue;
		  yourself
]

{ #category : 'list functions' }
FEELLibrary >> in: aList insertAt: position element: anElement [

	<feel: 'insert before' with: 'list: list, position: number, newItem: any' answers: 'list'>
	| index |
	index := self indexOf: position in: aList.
	^ self found: (aList copyReplaceFrom: index to: index - 1 with: { anElement })
]

{ #category : 'context functions' }
FEELLibrary >> in: aContext path: someKeys put: aValue [
	"All keys but the last one lead to a context."

	<feel: 'context put' with: 'context: context, keys: strings, value: any' answers: 'context'>
	| key inner |
	key := (self refuseNullIn: (self refuseEmpty: someKeys)) first.
	someKeys size = 1 ifTrue: [ ^ self in: aContext at: key put: aValue ].
	inner := aContext at: key ifAbsent: [ nil ].
	(FEELType context includes: inner) ifFalse: [
		self refuse: (String streamContents: [ :stream | stream << 'The entry ' << key << ' is no context' ]) ].
	^ self in: aContext at: key put: (run nested: [ self in: inner path: someKeys allButFirst put: aValue ])
]

{ #category : 'list functions' }
FEELLibrary >> in: aList removeAt: position [

	<feel: 'remove' with: 'list: list, position: number' answers: 'list'>
	| index |
	index := self indexOf: position in: aList.
	^ self found: (aList copyReplaceFrom: index to: index with: #(  ))
]

{ #category : 'string functions' }
FEELLibrary >> in: aString replace: pattern by: replacement flags: flags [

	<feel: 'replace' with: 'input: string, pattern: string, replacement: string, flags: string!?' answers: 'string'>
	^ (self patternFor: pattern flags: flags) replaceIn: aString by: (run read: replacement) run: run
]

{ #category : 'list functions' }
FEELLibrary >> in: aList replaceAt: position element: anElement [

	<feel: 'list replace' with: 'list: list, position: number, newItem: any' answers: 'list'>
	^ (self found: aList copy)
		  at: (self indexOf: position in: aList) put: anElement;
		  yourself
]

{ #category : 'list functions' }
FEELLibrary >> in: aList replaceMatching: aFunction element: anElement [

	<feel: 'list replace' with: 'list: list, match: function, newItem: any' answers: 'list'>
	^ self found: (aList collect: [ :each |
				   (self askFunction: aFunction with: each and: anElement)
					   ifTrue: [ anElement ]
					   ifFalse: [ each ] ])
]

{ #category : 'private' }
FEELLibrary >> indexOf: aPosition in: aCollection [
	"FEEL counts from 1, and from the end with a negative number. Signal a failure outside of the collection."

	| position index |
	position := self integerIn: aPosition.
	index := position < 0
		         ifTrue: [ aCollection size + position + 1 ]
		         ifFalse: [ position ].
	(index between: 1 and: aCollection size) ifFalse: [
			self refuse: ('There is no position {1} among {2}' format: {
						 (FEELType textOf: aPosition).
						 aCollection size }) ].
	^ index
]

{ #category : 'list functions' }
FEELLibrary >> indexesIn: aList of: anElement [

	<feel: 'index of' with: 'list: list, match: any' answers: 'numbers'>
	run steps: aList size.
	^ (1 to: aList size)
		  select: [ :index | FEELType is: (aList at: index) sameAs: anElement ]
		  thenCollect: [ :index | index asDecimal ]
]

{ #category : 'private' }
FEELLibrary >> integerIn: aNumber [
	"Answer the part of the number before the point as an Integer. A number such as 1E+999999999 has too many digits for that. I take a smaller one for it: no position, no date and no scale comes near to either."

	| greatest |
	greatest := Decimal fromString: '1E+40'.
	^ ((aNumber min: greatest) max: greatest negated) truncated
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue after: another [

	<feel: 'after' with: 'point1: any, point2: any' answers: 'boolean'>
	<feel: 'after' with: 'point: any, range: range' answers: 'boolean'>
	<feel: 'after' with: 'range: range, point: any' answers: 'boolean'>
	<feel: 'after' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self is: another before: aValue
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue before: another [

	<feel: 'before' with: 'point1: any, point2: any' answers: 'boolean'>
	<feel: 'before' with: 'point: any, range: range' answers: 'boolean'>
	<feel: 'before' with: 'range: range, point: any' answers: 'boolean'>
	<feel: 'before' with: 'range1: range, range2: range' answers: 'boolean'>
	| first second |
	first := self rangeOf: aValue.
	second := self rangeOf: another.
	^ self
		  answer: (self
				   either: (FEELType is: first end lessThan: second start)
				   or: (self both: (first endIncluded and: [ second startIncluded ]) not and: (FEELType is: first end equalTo: second start)))
		  about: aValue
		  and: another
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue coincidingWith: another [
	"A point and a range cannot coincide."

	<feel: 'coincides' with: 'point1: any, point2: any' answers: 'boolean'>
	<feel: 'coincides' with: 'range1: range, range2: range' answers: 'boolean'>
	| first second |
	(self isRange: aValue) = (self isRange: another) ifFalse: [ self refuseOrderOf: aValue and: another ].
	first := self rangeOf: aValue.
	second := self rangeOf: another.
	^ self
		  answer: (self both: (self startOf: first isLike: second) and: (self endOf: first isLike: second))
		  about: aValue
		  and: another
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue during: aRange [

	<feel: 'during' with: 'point: any, range: range' answers: 'boolean'>
	<feel: 'during' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self range: aRange includes: aValue
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue finishing: aRange [

	<feel: 'finishes' with: 'point: any, range: range' answers: 'boolean'>
	<feel: 'finishes' with: 'range1: range, range2: range' answers: 'boolean'>
	| isAtEnd first |
	first := self rangeOf: aValue.
	isAtEnd := self endOf: first isLike: aRange.
	^ self
		  answer: ((self isRange: aValue)
				   ifTrue: [ self both: isAtEnd and: (self start: aRange isNotAfter: first) ]
				   ifFalse: [ isAtEnd ])
		  about: aValue
		  and: aRange
]

{ #category : 'context functions' }
FEELLibrary >> is: aValue sameAs: another [
	"Unlike the operator =, two times with the same instant and different offsets are not the same. The value that a call with names leaves out is null."

	<feel: 'is' with: 'value1: any?, value2: any?' answers: 'boolean'>
	(aValue isNil or: [ another isNil ]) ifTrue: [ ^ aValue isNil and: [ another isNil ] ].
	^ aValue feelType class = another feelType class and: [
			  aValue feelType isTemporal
				  ifTrue: [ (FEELType textOf: aValue) = (FEELType textOf: another) ]
				  ifFalse: [ FEELType is: aValue sameAs: another ] ]
]

{ #category : 'range functions' }
FEELLibrary >> is: aValue starting: aRange [

	<feel: 'starts' with: 'point: any, range: range' answers: 'boolean'>
	<feel: 'starts' with: 'range1: range, range2: range' answers: 'boolean'>
	| isAtStart first |
	first := self rangeOf: aValue.
	isAtStart := self startOf: first isLike: aRange.
	^ self
		  answer: ((self isRange: aValue)
				   ifTrue: [ self both: isAtStart and: (self end: first isNotAfter: aRange) ]
				   ifFalse: [ isAtStart ])
		  about: aValue
		  and: aRange
]

{ #category : 'range functions' }
FEELLibrary >> isRange: aValue [

	^ FEELType range includes: aValue
]

{ #category : 'string functions' }
FEELLibrary >> join: someStrings with: delimiter [
	"A null in the list counts for nothing."

	<feel: 'string join' with: 'list: strings, delimiter: string!?' answers: 'string'>
	^ String streamContents: [ :stream |
			  (someStrings select: [ :each | each isNotNil ])
				  do: [ :each | stream nextPutAll: (run written: each) ]
				  separatedBy: [ delimiter ifNotNil: [ stream nextPutAll: (run written: delimiter) ] ] ]
]

{ #category : 'list functions' }
FEELLibrary >> least: aList [

	<feel: 'min' with: 'list...: list' answers: 'any'>
	^ self choose: aList by: [ :each :best | FEELType is: each lessThan: best ]
]

{ #category : 'private' }
FEELLibrary >> lengthFrom: aNumber [

	| length |
	length := self integerIn: aNumber.
	length < 1 ifTrue: [ self refuse: 'The length is less than 1' ].
	^ length
]

{ #category : 'list functions' }
FEELLibrary >> list: aList contains: anElement [

	<feel: 'list contains' with: 'list: list, element: any' answers: 'boolean'>
	run steps: aList size.
	^ aList anySatisfy: [ :each | FEELType is: each sameAs: anElement ]
]

{ #category : 'number functions' }
FEELLibrary >> logarithm: aNumber [

	<feel: 'log' with: 'number: number' answers: 'number'>
	aNumber > 0 ifFalse: [ self refuse: 'Only a number above 0 has a logarithm' ].
	^ aNumber ln
]

{ #category : 'string functions' }
FEELLibrary >> lowerCase: aString [

	<feel: 'lower case' with: 'string: string' answers: 'string'>
	^ run written: aString asLowercase
]

{ #category : 'list functions' }
FEELLibrary >> mean: numbers [

	<feel: 'mean' with: 'list...: numbers' answers: 'number'>
	^ (self sum: numbers) / numbers size asDecimal
]

{ #category : 'list functions' }
FEELLibrary >> median: numbers [

	<feel: 'median' with: 'list...: numbers' answers: 'number'>
	| sorted middle |
	numbers ifEmpty: [ ^ nil ].
	sorted := (self refuseNullIn: numbers) sorted.
	middle := sorted size + 1 // 2.
	^ sorted size odd
		  ifTrue: [ sorted at: middle ]
		  ifFalse: [ (sorted at: middle) + (sorted at: middle + 1) / 2 ]
]

{ #category : 'context functions' }
FEELLibrary >> merge: contexts [
	"A later context wins."

	<feel: 'context merge' with: 'contexts: contexts' answers: 'context'>
	| merged |
	merged := OrderedDictionary new.
	(self refuseNullIn: contexts) do: [ :each | merged addAll: (self found: each) ].
	^ merged
]

{ #category : 'list functions' }
FEELLibrary >> mode: numbers [

	<feel: 'mode' with: 'list...: numbers' answers: 'numbers'>
	| counts most |
	numbers ifEmpty: [ ^ numbers ].
	counts := (self refuseNullIn: numbers) asBag.
	most := counts sortedCounts first key.
	^ (numbers asSet select: [ :each | (counts occurrencesOf: each) = most ]) asArray sort
]

{ #category : 'number functions' }
FEELLibrary >> modulo: dividend by: divisor [
	"The result has the sign of the divisor."

	<feel: 'modulo' with: 'dividend: number, divisor: number' answers: 'number'>
	(dividend isZero not and: [ dividend adjustedExponent - divisor adjustedExponent > 6200 ]) ifTrue: [
			self refuse: ('{1} divided by {2} has too many digits' format: {
						 (FEELType textOf: dividend).
						 (FEELType textOf: divisor) }) ].
	^ dividend \\ divisor
]

{ #category : 'date functions' }
FEELLibrary >> monthOfYear: aDateAndTime [

	<feel: 'month of year' with: 'date: date and time' answers: 'string'>
	^ #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' ) at:
		  aDateAndTime month
]

{ #category : 'conversion functions' }
FEELLibrary >> monthsFrom: aDateAndTime to: anotherDateAndTime [

	<feel: 'years and months duration' with: 'from: date and time, to: date and time' answers: 'years and months duration'>
	^ FEELMonthsDuration from: aDateAndTime asFEELDate to: anotherDateAndTime asFEELDate
]

{ #category : 'boolean functions' }
FEELLibrary >> not: aValue [

	<feel: 'not' with: 'negand: any' answers: 'boolean'>
	aValue ifNil: [ ^ nil ].
	(FEELType boolean includes: aValue) ifFalse: [ self refuse: (FEELType shortTextOf: aValue) , ' is no boolean' ].
	^ aValue not
]

{ #category : 'date functions' }
FEELLibrary >> now [

	<feel: 'now' with: '' answers: 'date and time'>
	^ run now
]

{ #category : 'conversion functions' }
FEELLibrary >> numberFrom: aString [

	<feel: 'number' with: 'from: string' answers: 'number'>
	^ self numberIn: aString of: aString
]

{ #category : 'conversion functions' }
FEELLibrary >> numberFrom: aString groupedBy: grouping pointedBy: point [

	<feel: 'number' with: 'from: string, grouping separator: string!, decimal separator: string!' answers: 'number'>
	| text |
	(grouping isNil or: [ #( ' ' ',' '.' ) includes: grouping ]) ifFalse: [
		self refuse: 'The grouping separator is a space, a comma or a point' ].
	(point isNil or: [ #( ',' '.' ) includes: point ]) ifFalse: [ self refuse: 'The decimal separator is a comma or a point' ].
	(grouping isNotNil and: [ grouping = point ]) ifTrue: [ self refuse: 'The two separators are the same' ].
	run read: aString.
	text := grouping ifNil: [ aString ] ifNotNil: [ aString copyWithoutAll: grouping ].
	point = ',' ifTrue: [
			(text includes: $.) ifTrue: [ self refuseNumber: aString ].
			text := text copyReplaceAll: ',' with: '.' ].
	^ self numberIn: text of: aString
]

{ #category : 'private' }
FEELLibrary >> numberIn: text of: aString [
	"Read digits with one point at most, a sign, and an exponent."

	| stream |
	text size > 10000 ifTrue: [ self refuseNumber: aString ].
	stream := text readStream.
	(stream peekFor: $-) ifFalse: [ stream peekFor: $+ ].
	(self skipDigitsOf: stream) + ((stream peekFor: $.)
		 ifTrue: [ self skipDigitsOf: stream ]
		 ifFalse: [ 0 ]) = 0 ifTrue: [ self refuseNumber: aString ].
	((stream peekFor: $e) or: [ stream peekFor: $E ]) ifTrue: [
			(stream peekFor: $-) ifFalse: [ stream peekFor: $+ ].
			((self skipDigitsOf: stream) between: 1 and: 9) ifFalse: [ self refuseNumber: aString ] ].
	stream atEnd ifFalse: [ self refuseNumber: aString ].
	^ (Decimal fromString: text) + 0
]

{ #category : 'number functions' }
FEELLibrary >> odd: aNumber [

	<feel: 'odd' with: 'number: number' answers: 'boolean'>
	^ (self refuseFractionIn: aNumber) odd
]

{ #category : 'string functions' }
FEELLibrary >> partOf: aString after: match [

	<feel: 'substring after' with: 'string: string, match: string' answers: 'string'>
	| index |
	index := self positionOf: match in: aString.
	^ index = 0
		  ifTrue: [ '' ]
		  ifFalse: [ aString allButFirst: index + match size - 1 ]
]

{ #category : 'string functions' }
FEELLibrary >> partOf: aString before: match [

	<feel: 'substring before' with: 'string: string, match: string' answers: 'string'>
	| index |
	index := self positionOf: match in: aString.
	^ aString first: (index - 1 max: 0)
]

{ #category : 'list functions' }
FEELLibrary >> partOf: aList from: position length: length [

	<feel: 'sublist' with: 'list: list, start position: number, length: number?' answers: 'list'>
	| start stop |
	start := self indexOf: position in: aList.
	stop := length ifNil: [ aList size ] ifNotNil: [ start + (self lengthFrom: length) - 1 ].
	stop > aList size ifTrue: [ self refuse: 'The list ends before the part does' ].
	^ self found: (aList copyFrom: start to: stop)
]

{ #category : 'private' }
FEELLibrary >> patternFor: aString flags: flags [
	"A loop often asks for the same pattern again."

	| key |
	key := {
		       (run read: aString).
		       (flags ifNil: [ '' ]) }.
	patterns ifNil: [ patterns := Dictionary new ].
	patterns size > 100 ifTrue: [ patterns removeAll ].
	^ patterns at: key ifAbsentPut: [ FEELRegex pattern: key first flags: key second ]
]

{ #category : 'private' }
FEELLibrary >> positionOf: match in: aString [
	"Answer 0 when the text does not hold the match. Compare the codes: a capital is another letter. In the worst case the whole match is compared at each place of the text."

	run steps: aString size // 4 * (match size // 100 + 1).
	^ match ifEmpty: [ 1 ] ifNotEmpty: [ aString indexOfSubCollection: match ]
]

{ #category : 'list functions' }
FEELLibrary >> product: numbers [

	<feel: 'product' with: 'list...: numbers' answers: 'number'>
	self refuseNullIn: (self refuseEmpty: numbers).
	^ numbers inject: 1 asDecimal into: [ :product :each | product * each ]
]

{ #category : 'range functions' }
FEELLibrary >> range: aRange finishedBy: aValue [

	<feel: 'finished by' with: 'range: range, point: any' answers: 'boolean'>
	<feel: 'finished by' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self is: aValue finishing: aRange
]

{ #category : 'range functions' }
FEELLibrary >> range: aRange includes: aValue [
	"A closed end belongs to the range, whatever the other end is: (>= 2) includes 2."

	<feel: 'includes' with: 'range: range, point: any' answers: 'boolean'>
	<feel: 'includes' with: 'range1: range, range2: range' answers: 'boolean'>
	| second isInside |
	second := self rangeOf: aValue.
	isInside := self both: (self start: aRange isNotAfter: second) and: (self end: second isNotAfter: aRange).
	(self isRange: aValue) ifFalse: [
		isInside := self
			            either: isInside
			            or: (self either: (self startOf: aRange isLike: second) or: (self endOf: aRange isLike: second)) ].
	^ self answer: isInside about: aRange and: aValue
]

{ #category : 'range functions' }
FEELLibrary >> range: first meets: second [

	<feel: 'meets' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self
		  answer: (self both: (first endIncluded and: [ second startIncluded ]) and: (FEELType is: first end equalTo: second start))
		  about: first
		  and: second
]

{ #category : 'range functions' }
FEELLibrary >> range: first metBy: second [

	<feel: 'met by' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self range: second meets: first
]

{ #category : 'range functions' }
FEELLibrary >> range: first overlaps: second [

	<feel: 'overlaps' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self answer: (self both: (self range: first reaches: second) and: (self range: second reaches: first)) about: first and: second
]

{ #category : 'range functions' }
FEELLibrary >> range: first overlapsAfter: second [
	"The first starts inside of the second, and does not end before it."

	<feel: 'overlaps after' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self range: second overlapsBefore: first
]

{ #category : 'range functions' }
FEELLibrary >> range: first overlapsBefore: second [
	"The first starts before the second does, and ends inside of it."

	<feel: 'overlaps before' with: 'range1: range, range2: range' answers: 'boolean'>
	| startsBefore |
	startsBefore := self
		                either: (FEELType is: first start lessThan: second start)
		                or:
		                (self
			                 both: (first startIncluded and: [ second startIncluded not ])
			                 and: (FEELType is: first start equalTo: second start)).
	^ self
		  answer:
		  (self both: startsBefore and: (self both: (self range: first reaches: second) and: (self end: first isNotAfter: second)))
		  about: first
		  and: second
]

{ #category : 'range functions' }
FEELLibrary >> range: first reaches: second [
	"Say whether the first goes on until the start of the second, or answer nil."

	^ self
		  either: (FEELType is: second start lessThan: first end)
		  or: (self both: (first endIncluded and: [ second startIncluded ]) and: (FEELType is: first end equalTo: second start))
]

{ #category : 'range functions' }
FEELLibrary >> range: aRange startedBy: aValue [

	<feel: 'started by' with: 'range: range, point: any' answers: 'boolean'>
	<feel: 'started by' with: 'range1: range, range2: range' answers: 'boolean'>
	^ self is: aValue starting: aRange
]

{ #category : 'conversion functions' }
FEELLibrary >> rangeFrom: aString [
	"The text may hold values, but no names and no operators. One end may be left out, as in [2..) and (..2]. To read an expression is more work than to read a string."

	<feel: 'range' with: 'from: string' answers: 'range'>
	| node |
	run steps: aString size.
	node := [ (FEELParser on: aString) rangeLiteral ]
		        on: FEELSyntaxError
		        do: [ :failure | self refuse: failure messageText ].
	(node isRange and: [ node children allSatisfy: [ :each | each isPlainValue ] ]) ifFalse: [
		self refuse: (FEELType shortTextOf: aString) , ' is no range between two values' ].
	^ node evaluateIn: (FEELScope run: run)
]

{ #category : 'private' }
FEELLibrary >> rangeOf: aValue [
	"A point is a range from itself to itself. A range such as (< 10) has one end, which is enough for some of the functions."

	aValue ifNil: [ self refuse: 'An argument is null' ].
	(self isRange: aValue) ifTrue: [ ^ aValue ].
	(FEELType is: aValue lessThan: aValue) ifNil: [
		self refuse: ('{1} has no place in an order' format: { (FEELType shortTextOf: aValue) }) ].
	^ FEELRange from: aValue to: aValue
]

{ #category : 'private' }
FEELLibrary >> readerOn: aString [

	run steps: aString size.
	^ FEELTemporalReader on: aString
]

{ #category : 'private' }
FEELLibrary >> refuse: aString [

	^ FEELFailure signal: aString
]

{ #category : 'private' }
FEELLibrary >> refuseEmpty: aCollection [

	aCollection ifEmpty: [ self refuse: 'The list is empty' ].
	^ aCollection
]

{ #category : 'private' }
FEELLibrary >> refuseFractionIn: aNumber [
	"A number with a fraction is neither even nor odd."

	aNumber isIntegral ifFalse: [ self refuse: (FEELType shortTextOf: aNumber) , ' is no whole number' ].
	^ aNumber
]

{ #category : 'private' }
FEELLibrary >> refuseNullIn: aCollection [

	(aCollection includes: nil) ifTrue: [ self refuse: 'The list holds a null' ].
	^ aCollection
]

{ #category : 'private' }
FEELLibrary >> refuseNumber: aString [

	^ self refuse: (FEELType shortTextOf: aString) , ' is no number'
]

{ #category : 'private' }
FEELLibrary >> refuseOrderOf: aValue and: another [

	^ self refuse: ('{1} and {2} have no order' format: {
				   (FEELType shortTextOf: aValue).
				   (FEELType shortTextOf: another) })
]

{ #category : 'list functions' }
FEELLibrary >> reverse: aList [

	<feel: 'reverse' with: 'list: list' answers: 'list'>
	^ self found: aList reversed
]

{ #category : 'private' }
FEELLibrary >> round: aNumber to: scale by: aSymbol [
	"The scale is a number of digits after the point. A number with fewer digits stays as it is."

	| digits |
	digits := scale ifNil: [ 0 ] ifNotNil: [ self integerIn: scale ].
	(digits between: -6111 and: 6176) ifFalse: [ self refuse: 'The scale is less than -6111 or more than 6176' ].
	^ aNumber exponent >= digits negated
		  ifTrue: [ aNumber ]
		  ifFalse: [ aNumber roundedTo: digits mode: aSymbol ]
]

{ #category : 'number functions' }
FEELLibrary >> roundDown: aNumber scale: scale [

	<feel: 'round down' with: 'n: number, scale: number' answers: 'number'>
	^ self round: aNumber to: scale by: #down
]

{ #category : 'number functions' }
FEELLibrary >> roundHalfDown: aNumber scale: scale [

	<feel: 'round half down' with: 'n: number, scale: number' answers: 'number'>
	^ self round: aNumber to: scale by: #halfDown
]

{ #category : 'number functions' }
FEELLibrary >> roundHalfUp: aNumber scale: scale [

	<feel: 'round half up' with: 'n: number, scale: number' answers: 'number'>
	^ self round: aNumber to: scale by: #halfUp
]

{ #category : 'number functions' }
FEELLibrary >> roundUp: aNumber scale: scale [

	<feel: 'round up' with: 'n: number, scale: number' answers: 'number'>
	^ self round: aNumber to: scale by: #up
]

{ #category : 'initialization' }
FEELLibrary >> setRun: aFEELRun [

	run := aFEELRun
]

{ #category : 'private' }
FEELLibrary >> skipDigitsOf: aStream [

	| count |
	count := 0.
	[ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [
			aStream next.
			count := count + 1 ].
	^ count
]

{ #category : 'list functions' }
FEELLibrary >> sort: aList by: aFunction [
	"The function says whether its first argument comes before the second."

	<feel: 'sort' with: 'list: list, precedes: function' answers: 'list'>
	^ self found: (aList sorted: [ :a :b | (self askFunction: aFunction with: b and: a) not ])
]

{ #category : 'string functions' }
FEELLibrary >> split: aString by: delimiter [

	<feel: 'split' with: 'string: string, delimiter: string' answers: 'strings'>
	^ self found: ((self patternFor: delimiter flags: nil) split: aString run: run)
]

{ #category : 'number functions' }
FEELLibrary >> squareRoot: aNumber [

	<feel: 'sqrt' with: 'number: number' answers: 'number'>
	aNumber negative & aNumber isZero not ifTrue: [ self refuse: 'A negative number has no square root' ].
	^ aNumber squareRoot
]

{ #category : 'list functions' }
FEELLibrary >> standardDeviation: numbers [
	"The standard takes the deviation of a sample, so it divides by one less than the size."

	<feel: 'stddev' with: 'list...: numbers' answers: 'number'>
	| mean |
	numbers size < 2 ifTrue: [ self refuse: 'The deviation needs at least two numbers' ].
	mean := self mean: numbers.
	^ ((numbers inject: 0 into: [ :sum :each | sum + (each - mean) squared ]) / (numbers size - 1)) squareRoot
]

{ #category : 'range functions' }
FEELLibrary >> start: first isNotAfter: second [

	^ self
		  either: (FEELType is: first start lessThan: second start)
		  or: (self both: (first startIncluded or: [ second startIncluded not ]) and: (FEELType is: first start equalTo: second start))
]

{ #category : 'range functions' }
FEELLibrary >> startOf: first isLike: second [

	^ self both: first startIncluded = second startIncluded and: (FEELType is: first start equalTo: second start)
]

{ #category : 'string functions' }
FEELLibrary >> string: aString contains: match [

	<feel: 'contains' with: 'string: string, match: string' answers: 'boolean'>
	^ (self positionOf: match in: aString) > 0
]

{ #category : 'string functions' }
FEELLibrary >> string: aString endsWith: match [

	<feel: 'ends with' with: 'string: string, match: string' answers: 'boolean'>
	^ match isEmpty or: [ aString endsWith: (run read: match) ]
]

{ #category : 'string functions' }
FEELLibrary >> string: aString matches: pattern flags: flags [

	<feel: 'matches' with: 'input: string, pattern: string, flags: string!?' answers: 'boolean'>
	^ (self patternFor: pattern flags: flags) isFoundIn: aString run: run
]

{ #category : 'string functions' }
FEELLibrary >> string: aString startsWith: match [

	<feel: 'starts with' with: 'string: string, match: string' answers: 'boolean'>
	^ match isEmpty or: [ aString beginsWith: (run read: match) ]
]

{ #category : 'conversion functions' }
FEELLibrary >> stringFrom: aValue [
	"The types count the text while they write it."

	<feel: 'string' with: 'from: any' answers: 'string'>
	^ aValue ifNotNil: [ FEELType textOf: aValue ]
]

{ #category : 'string functions' }
FEELLibrary >> stringLength: aString [

	<feel: 'string length' with: 'string: string' answers: 'number'>
	^ aString size
]

{ #category : 'string functions' }
FEELLibrary >> substringOf: aString from: position length: length [

	<feel: 'substring' with: 'string: string, start position: number, length: number?' answers: 'string'>
	| start stop |
	start := self indexOf: position in: aString.
	stop := length ifNil: [ aString size ] ifNotNil: [ start + (self lengthFrom: length) - 1 min: aString size ].
	^ run written: (aString copyFrom: start to: stop)
]

{ #category : 'list functions' }
FEELLibrary >> sum: numbers [

	<feel: 'sum' with: 'list...: numbers' answers: 'number'>
	self refuseNullIn: (self refuseEmpty: numbers).
	run steps: numbers size.
	^ numbers inject: 0 asDecimal into: [ :sum :each | sum + each ]
]

{ #category : 'conversion functions' }
FEELLibrary >> timeFrom: aString [

	<feel: 'time' with: 'from: string' answers: 'time'>
	^ (self readerOn: aString) time
]

{ #category : 'conversion functions' }
FEELLibrary >> timeFromTemporal: aDateAndTime [

	<feel: 'time' with: 'from: date and time' answers: 'time'>
	^ aDateAndTime time
]

{ #category : 'conversion functions' }
FEELLibrary >> timeFromTime: aTime [

	<feel: 'time' with: 'from: time' answers: 'time'>
	^ aTime
]

{ #category : 'conversion functions' }
FEELLibrary >> timeOfHour: hour minute: minute second: second offset: aDuration [

	<feel: 'time' with: 'hour: number, minute: number, second: number, offset: duration!?' answers: 'time'>
	| hours minutes nanoseconds |
	hours := self integerIn: hour.
	minutes := self integerIn: minute.
	nanoseconds := self integerIn: second * 1000000000.
	((hours between: 0 and: 23) and: [ (minutes between: 0 and: 59) and: [ nanoseconds between: 0 and: 59999999999 ] ]) ifFalse: [
			self refuse: ('There is no time {1}:{2}:{3}' format: {
						 (FEELType textOf: hour).
						 (FEELType textOf: minute).
						 (FEELType textOf: second) }) ].
	^ FEELTime nanoseconds: hours * 60 + minutes * 60000000000 + nanoseconds zone: (aDuration ifNotNil: [ self zoneFor: aDuration ])
]

{ #category : 'date functions' }
FEELLibrary >> today [

	<feel: 'today' with: '' answers: 'date'>
	^ run now asFEELDate
]

{ #category : 'private' }
FEELLibrary >> truthOf: aBoolean with: aValue and: another [

	^ aBoolean ifNil: [ self refuseOrderOf: aValue and: another ]
]

{ #category : 'list functions' }
FEELLibrary >> union: someLists [

	<feel: 'union' with: 'list...: lists' answers: 'list'>
	^ self distinct: (self concatenate: someLists)
]

{ #category : 'string functions' }
FEELLibrary >> upperCase: aString [

	<feel: 'upper case' with: 'string: string' answers: 'string'>
	^ run written: aString asUppercase
]

{ #category : 'context functions' }
FEELLibrary >> valueIn: aContext at: aKey [

	<feel: 'get value' with: 'm: context, key: string' answers: 'any'>
	^ aContext at: (run read: aKey) ifAbsent: [ nil ]
]

{ #category : 'context functions' }
FEELLibrary >> valueIn: aContext path: someKeys [

	<feel: 'get value' with: 'm: context, keys: strings' answers: 'any'>
	^ (self refuseNullIn: (self refuseEmpty: someKeys))
		  inject: aContext
		  into: [ :value :each | (FEELType context includes: value) ifTrue: [ value at: (run read: each) ifAbsent: [ nil ] ] ]
]

{ #category : 'date functions' }
FEELLibrary >> weekOfYear: aDateAndTime [

	<feel: 'week of year' with: 'date: date and time' answers: 'number'>
	^ aDateAndTime asFEELDate weekOfYear
]

{ #category : 'private' }
FEELLibrary >> zoneFor: aDuration [

	| seconds |
	seconds := aDuration signed: aDuration wholeSeconds.
	seconds abs > (18 * 3600) ifTrue: [ self refuse: 'An offset has at most 18 hours' ].
	^ FEELZone offset: seconds
]
