"
I compute the value of an expression a second time, straight from the tables of the standard, DMN 1.5. I use nothing of the operators and functions of the library, so that a fault there gives another value than mine.

	(DMNJudgeStandard new textOf: '3 in (1, null)')	""'null'""

I exist because a reason for a difference says why the other engine is wrong, and not that this project is right. So I know only what the two engines disagree about. For all else that stands inside of an expression I take the value of the library, which the other engine has checked. The text of an expression is nil when I do not know its outermost operation.
"
Class {
	#name : 'DMNJudgeStandard',
	#superclass : 'Object',
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'accessing' }
DMNJudgeStandard class >> functions [
	"From the name of a function to the message that computes its value from an Array of arguments."

	^ {
		  ('concatenate' -> #concatenate:).
		  ('date and time' -> #dateAndTime:).
		  ('distinct values' -> #distinctValues:).
		  ('duration' -> #duration:).
		  ('get entries' -> #entries:).
		  ('index of' -> #indexOf:).
		  ('is' -> #sameness:).
		  ('list contains' -> #listContains:).
		  ('max' -> #max:).
		  ('min' -> #min:).
		  ('mode' -> #mode:).
		  ('modulo' -> #modulo:).
		  ('number' -> #number:).
		  ('string' -> #string:).
		  ('string join' -> #stringJoin:).
		  ('sum' -> #sum:).
		  ('time' -> #time:).
		  ('union' -> #union:) } asDictionary
]

{ #category : 'accessing' }
DMNJudgeStandard class >> operations [
	"From the class of a node to the message that computes its value."

	^ {
		  (FEELArithmeticNode -> #arithmetic:in:).
		  (FEELBetweenNode -> #between:in:).
		  (FEELComparisonNode -> #comparison:in:).
		  (FEELComparisonTest -> #openRange:in:).
		  (FEELContextNode -> #context:in:).
		  (FEELFilterNode -> #filter:in:).
		  (FEELForNode -> #loop:in:).
		  (FEELIfNode -> #choice:in:).
		  (FEELInstanceOfNode -> #instance:in:).
		  (FEELInvocationNode -> #invocation:in:).
		  (FEELListNode -> #list:in:).
		  (FEELLogicNode -> #logic:in:).
		  (FEELMembershipNode -> #membership:in:).
		  (FEELNegationNode -> #negation:in:).
		  (FEELPathNode -> #path:in:).
		  (FEELQuantifiedNode -> #quantified:in:).
		  (FEELRangeNode -> #range:in:) } asDictionary
]

{ #category : 'accessing' }
DMNJudgeStandard class >> rangeFormulas [
	"The formulas of Table 78. Under the name of the function stands first which of a and b is a range: r, or a point: p."

	^ {
		  ('before'
		   ->
			   #( pp 'a < b' pr 'a < b.start or (a = b.start and not(b.start included))'
			      rp 'a.end < b or (a.end = b and not(a.end included))' rr 'a.end < b.start or ((not(a.end included) or not(b.start included)) and a.end = b.start)' )).
		  ('after'
		   ->
			   #( pp 'a > b' pr 'a > b.end or (a = b.end and not(b.end included))' rp 'a.start > b or (a.start = b and not(a.start included))'
			      rr 'a.start > b.end or ((not(a.start included) or not(b.end included)) and a.start = b.end)' )).
		  ('meets' -> #( rr 'a.end included and b.start included and a.end = b.start' )).
		  ('met by' -> #( rr 'a.start included and b.end included and a.start = b.end' )).
		  ('overlaps'
		   ->
		   #( rr '(a.end > b.start or (a.end = b.start and a.end included and b.start included)) and (a.start < b.end or (a.start = b.end and a.start included and b.end included))' )).
		  ('overlaps before'
		   ->
		   #( rr '(a.start < b.start or (a.start = b.start and a.start included and not(b.start included))) and (a.end > b.start or (a.end = b.start and a.end included and b.start included)) and (a.end < b.end or (a.end = b.end and (not(a.end included) or b.end included)))' )).
		  ('overlaps after'
		   ->
		   #( rr '(b.start < a.start or (b.start = a.start and b.start included and not(a.start included))) and (b.end > a.start or (b.end = a.start and b.end included and a.start included)) and (b.end < a.end or (b.end = a.end and (not(b.end included) or a.end included)))' )).
		  ('finishes'
		   ->
		   #( pr 'b.end included and b.end = a' rr 'a.end included = b.end included and a.end = b.end and (a.start > b.start or (a.start = b.start and (not(a.start included) or b.start included)))' )).
		  ('finished by'
		   ->
		   #( rp 'a.end included and a.end = b' rr 'a.end included = b.end included and a.end = b.end and (a.start < b.start or (a.start = b.start and (a.start included or not(b.start included))))' )).
		  ('includes' -> #( rp '(a.start < b and a.end > b) or (a.start = b and a.start included) or (a.end = b and a.end included)'
		      rr '(a.start < b.start or (a.start = b.start and (a.start included or not(b.start included)))) and (a.end > b.end or (a.end = b.end and (a.end included or not(b.end included))))' )).
		  ('during' -> #( pr '(b.start < a and b.end > a) or (b.start = a and b.start included) or (b.end = a and b.end included)'
		      rr '(b.start < a.start or (b.start = a.start and (b.start included or not(a.start included)))) and (b.end > a.end or (b.end = a.end and (b.end included or not(a.end included))))' )).
		  ('starts'
		   ->
		   #( pr 'b.start = a and b.start included' rr 'a.start = b.start and a.start included = b.start included and (a.end < b.end or (a.end = b.end and (not(a.end included) or b.end included)))' )).
		  ('started by'
		   ->
		   #( rp 'a.start = b and a.start included' rr 'a.start = b.start and a.start included = b.start included and (b.end < a.end or (b.end = a.end and (not(b.end included) or a.end included)))' )).
		  ('coincides'
		   ->
		   #( pp 'a = b' rr 'a.start = b.start and a.start included = b.start included and a.end = b.end and a.end included = b.end included' )) }
		  asDictionary
]

{ #category : 'operations' }
DMNJudgeStandard >> areNumbers: someValues [

	^ someValues allSatisfy: [ :each | FEELType number includes: each ]
]

{ #category : 'operations' }
DMNJudgeStandard >> arithmetic: aNode in: aFEELScope [
	"Tables 57 to 60."

	| values left right operator |
	values := self valuesOf: aNode children in: aFEELScope.
	left := values first.
	right := values second.
	operator := aNode operator.
	(values anySatisfy: [ :each | self neverCounts: each ]) ifTrue: [ ^ nil ].
	(self areNumbers: values) ifTrue: [ ^ self number: left asTrueFraction do: operator with: right asTrueFraction ].
	(left feelType isDuration and: [ (self areNumbers: { right }) and: [ #( '*' '/' ) includes: operator ] ]) ifTrue: [
		^ self duration: left do: operator with: right asTrueFraction ].
	(right feelType isDuration and: [ (self areNumbers: { left }) and: [ operator = '*' ] ]) ifTrue: [
		^ self duration: right do: operator with: left asTrueFraction ].
	(left feelType isDuration and: [ (self kindOf: left) = (self kindOf: right) ]) ifTrue: [
			operator = '/' ifTrue: [ ^ self number: left amount do: operator with: right amount ].
			(#( '+' '-' ) includes: operator) ifTrue: [ ^ left class amount: (left amount perform: operator asSymbol with: right amount) ] ].
	(operator = '-' and: [ values allSatisfy: [ :each | FEELType time includes: each ] ]) ifTrue: [
			^ FEELDaysDuration nanoseconds:
				  (self keyOf: left beside: right) - (self keyOf: right beside: left) * (10 raisedTo: 9) + left nanosecond - right nanosecond ].
	((FEELType time includes: left) and: [ FEELType monthsDuration includes: right ]) ifTrue: [ ^ nil ].
	((FEELType time includes: right) and: [ FEELType monthsDuration includes: left ]) ifTrue: [ ^ nil ].
	^ self unknown
]

{ #category : 'operations' }
DMNJudgeStandard >> between: aNode in: aFEELScope [
	"Table 55: x >= a and x <= b."

	| values |
	values := self valuesOf: aNode children in: aFEELScope.
	^ self
		  both: (self is: values second before: values first orEqual: true)
		  and: (self is: values first before: values third orEqual: true)
]

{ #category : 'comparing' }
DMNJudgeStandard >> both: aValue and: another [
	"Table 50. A value that is no boolean counts as null."

	(aValue == false or: [ another == false ]) ifTrue: [ ^ false ].
	^ (aValue == true and: [ another == true ]) ifTrue: [ true ]
]

{ #category : 'operations' }
DMNJudgeStandard >> choice: aNode in: aFEELScope [

	| nodes |
	nodes := aNode children.
	^ self
		  valueOf: ((self valueOf: nodes first in: aFEELScope) == true
				   ifTrue: [ nodes second ]
				   ifFalse: [ nodes third ])
		  in: aFEELScope
]

{ #category : 'comparing' }
DMNJudgeStandard >> codes: someIntegers before: others [

	1 to: (someIntegers size min: others size) do: [ :index |
	(someIntegers at: index) = (others at: index) ifFalse: [ ^ (someIntegers at: index) < (others at: index) ] ].
	^ someIntegers size < others size
]

{ #category : 'functions' }
DMNJudgeStandard >> compareRanges: someValues with: someFormulas [
	"Table 78 is about ranges, and points that have an order."

	| kinds formula |
	someValues size = 2 ifFalse: [ ^ self unknown ].
	(someValues allSatisfy: [ :each | (FEELType range includes: each) or: [ (self less: each than: each) isNotNil ] ]) ifFalse: [
		^ nil ].
	kinds := someValues collect: [ :each |
			         (FEELType range includes: each)
				         ifTrue: [ $r ]
				         ifFalse: [ $p ] ].
	formula := someFormulas pairsDo: [ :key :text |
			           key asString = (String withAll: kinds) ifTrue: [
					           ^ self valueOf: (FEELParser on: text) expression in: ((FEELScope run: FEELRun new) inner: {
								              ('a' -> someValues first).
								              ('b' -> someValues second) } asDictionary) ] ].
	^ nil
]

{ #category : 'operations' }
DMNJudgeStandard >> comparison: aNode in: aFEELScope [

	| values |
	values := self valuesOf: aNode children in: aFEELScope.
	^ aNode operator
		  caseOf: {
				  ([ '=' ] -> [ self is: values first equalTo: values second ]).
				  ([ '!=' ] -> [ self not: (self is: values first equalTo: values second) ]).
				  ([ '<' ] -> [ self less: values first than: values second ]).
				  ([ '>' ] -> [ self less: values second than: values first ]).
				  ([ '<=' ] -> [ self is: values first before: values second orEqual: true ]).
				  ([ '>=' ] -> [ self is: values second before: values first orEqual: true ]) }
		  otherwise: [ self unknown ]
]

{ #category : 'evaluating' }
DMNJudgeStandard >> compute: aNode in: aFEELScope [
	"Signal NotFound when I do not know the operation."

	^ self perform: (self class operations at: aNode class ifAbsent: [ self unknown ]) with: aNode with: aFEELScope
]

{ #category : 'functions' }
DMNJudgeStandard >> concatenate: someValues [

	(someValues includes: nil) ifTrue: [ ^ nil ].
	^ someValues inject: #(  ) into: [ :all :each | all , (self listFrom: each) ]
]

{ #category : 'operations' }
DMNJudgeStandard >> context: aNode in: aFEELScope [
	"10.3.2.6: an entry sees those before it."

	| context inner |
	context := OrderedDictionary new.
	inner := aFEELScope inner: context.
	aNode entries do: [ :each | context at: each key put: (self valueOf: each value in: inner) ].
	^ context
]

{ #category : 'functions' }
DMNJudgeStandard >> dateAndTime: someValues [
	"Table 72: the second argument is a time, and no date and time becomes one."

	(someValues size = 2 and: [ FEELType dateAndTime includes: someValues second ]) ifTrue: [ ^ nil ].
	^ self unknown
]

{ #category : 'functions' }
DMNJudgeStandard >> distinctValues: someValues [

	| found |
	(someValues size = 1 and: [ someValues first isNotNil ]) ifFalse: [ ^ self unknown ].
	found := OrderedCollection new.
	(self listFrom: someValues first) do: [ :each |
		(found anySatisfy: [ :other | (self is: each equalTo: other) == true ]) ifFalse: [ found add: each ] ].
	^ found asArray
]

{ #category : 'operations' }
DMNJudgeStandard >> does: aValue pass: aTest in: aFEELScope [
	"Grammar rule 49: a condition is the answer itself. A range without a value has no answer."

	| value isCondition |
	aTest usesInput ifTrue: [ ^ self unknown ].
	value := self valueOf: aTest expression in: aFEELScope.
	(value isNil and: [ aTest expression isRange ]) ifTrue: [ ^ nil ].
	isCondition := (FEELType boolean includes: value) and: [
		               aTest expression isConstant not and: [ (FEELType boolean includes: aValue) not ] ].
	^ isCondition
		  ifTrue: [ value ]
		  ifFalse: [ self is: aValue in: value ]
]

{ #category : 'functions' }
DMNJudgeStandard >> duration: someValues [
	"Table 72: duration reads what string writes. I know no other texts."

	| value |
	(someValues size = 1 and: [ someValues first isString ]) ifFalse: [ ^ self unknown ].
	value := FEEL evaluate: 'duration(text)' with: { ('text' -> someValues first) }.
	((FEELType daysDuration includes: value) and: [ (self textOfDuration: value amount) = someValues first ]) ifFalse: [
		^ self unknown ].
	^ value
]

{ #category : 'operations' }
DMNJudgeStandard >> duration: aDuration do: anOperator with: aFraction [
	"The numbers have 34 digits, and a nanosecond or a month is the smallest part."

	^ (self number: aDuration amount do: anOperator with: aFraction) ifNotNil: [ :amount |
		  aDuration class amount: amount asTrueFraction truncated ]
]

{ #category : 'comparing' }
DMNJudgeStandard >> either: aValue or: another [

	(aValue == true or: [ another == true ]) ifTrue: [ ^ true ].
	^ (aValue == false and: [ another == false ]) ifTrue: [ false ]
]

{ #category : 'operations' }
DMNJudgeStandard >> element: aNumber of: aList [

	(aNumber isInteger and: [ aNumber abs between: 1 and: aList size ]) ifFalse: [ ^ nil ].
	^ aList at: (aNumber > 0
			   ifTrue: [ aNumber ]
			   ifFalse: [ aList size + 1 + aNumber ])
]

{ #category : 'functions' }
DMNJudgeStandard >> entries: someValues [
	"Table 79."

	(someValues size = 1 and: [ FEELType context accepts: someValues first ]) ifFalse: [ ^ self unknown ].
	^ someValues first associations
		  collect: [ :each |
				  OrderedDictionary new
					  at: 'key' put: each key;
					  at: 'value' put: each value;
					  yourself ]
		  as: Array
]

{ #category : 'functions' }
DMNJudgeStandard >> extremeOf: someValues by: aBlock [
	"Table 75. The values have one order, so that each can be compared with itself and with the first one."

	| list best |
	list := someValues size = 1
		        ifTrue: [ someValues first ifNil: [ ^ nil ] ifNotNil: [ :value | self listFrom: value ] ]
		        ifFalse: [ someValues ].
	list ifEmpty: [ ^ nil ].
	best := list first.
	list do: [ :each |
			| isBetter |
			isBetter := aBlock value: each value: best.
			isBetter ifNil: [ ^ nil ].
			isBetter ifTrue: [ best := each ] ].
	^ best
]

{ #category : 'operations' }
DMNJudgeStandard >> filter: aNode in: aFEELScope [
	"Table 68 and 10.3.2.5."

	| value list selected |
	value := self valueOf: aNode target in: aFEELScope.
	value ifNil: [ ^ nil ].
	list := self listFrom: value.
	list ifEmpty: [
		^ (self areNumbers: { (self valueOf: aNode condition in: (aNode scopeFor: nil in: aFEELScope)) }) ifFalse: [ #(  ) ] ].
	selected := OrderedCollection new.
	list do: [ :each |
			| answer |
			answer := self valueOf: aNode condition in: (aNode scopeFor: each in: aFEELScope).
			(self areNumbers: { answer }) ifTrue: [ ^ self element: answer asTrueFraction of: list ].
			answer == true ifTrue: [ selected add: each ] ].
	^ selected asArray
]

{ #category : 'functions' }
DMNJudgeStandard >> indexOf: someValues [

	| found |
	(someValues size = 2 and: [ someValues first isNotNil ]) ifFalse: [ ^ self unknown ].
	found := OrderedCollection new.
	(self listFrom: someValues first) doWithIndex: [ :each :index |
		(self is: each equalTo: someValues second) == true ifTrue: [ found add: index asDecimal ] ].
	^ found asArray
]

{ #category : 'operations' }
DMNJudgeStandard >> instance: aNode in: aFEELScope [
	"10.3.2.9.2: null conforms to every type."

	| value |
	value := self valueOf: aNode children first in: aFEELScope.
	aNode type = (FEELType listOf: FEELType number) ifFalse: [ ^ self unknown ].
	value ifNil: [ ^ false ].
	^ (self isList: value) and: [ value allSatisfy: [ :each | each isNil or: [ self areNumbers: { each } ] ] ]
]

{ #category : 'loops' }
DMNJudgeStandard >> integersFrom: anInteger to: another [

	(another - anInteger) abs > 100000 ifTrue: [ ^ self unknown ].
	^ (anInteger to: another by: (another < anInteger
			    ifTrue: [ -1 ]
			    ifFalse: [ 1 ])) asArray
]

{ #category : 'functions' }
DMNJudgeStandard >> invocation: aNode in: aFEELScope [

	| name arguments |
	(aNode names isNil and: [ aNode function isVariable ]) ifFalse: [ ^ self unknown ].
	name := aNode function name.
	(name = 'sort' and: [ aNode arguments size = 2 and: [ aNode arguments second isKindOf: FEELFunctionNode ] ]) ifTrue: [
		^ self sort: (self valueOf: aNode arguments first in: aFEELScope) by: aNode arguments second in: aFEELScope ].
	(self class rangeFormulas includesKey: name) ifTrue: [
		^ self compareRanges: (self valuesOf: aNode arguments in: aFEELScope) with: (self class rangeFormulas at: name) ].
	(self class functions includesKey: name) ifFalse: [ ^ self unknown ].
	arguments := self valuesOf: aNode arguments in: aFEELScope.
	^ self perform: (self class functions at: name) with: arguments
]

{ #category : 'comparing' }
DMNJudgeStandard >> is: aValue before: another orEqual: aBoolean [

	| isLess |
	isLess := self less: aValue than: another.
	^ aBoolean
		  ifTrue: [ isLess ifNotNil: [ self either: isLess or: (self is: aValue equalTo: another) ] ]
		  ifFalse: [ isLess ]
]

{ #category : 'comparing' }
DMNJudgeStandard >> is: aValue equalTo: another [
	"Table 53."

	| type |
	(aValue isNil and: [ another isNil ]) ifTrue: [ ^ true ].
	(aValue isNil or: [ another isNil ]) ifTrue: [ ^ false ].
	(self kindOf: aValue) = (self kindOf: another) ifFalse: [ ^ nil ].
	type := aValue feelType.
	type isList ifTrue: [ ^ self list: aValue equalTo: another ].
	(FEELType context accepts: aValue) ifTrue: [
			^ aValue keys asSet = another keys asSet and: [
				  self list: aValue values equalTo: (aValue keys collect: [ :each | another at: each ]) ] ].
	(type isTemporal or: [ type isDuration ]) ifTrue: [
		^ (self keyOf: aValue beside: another) = (self keyOf: another beside: aValue) ].
	(FEELType range includes: aValue) ifTrue: [
			^ aValue startIncluded = another startIncluded and: [
					  aValue endIncluded = another endIncluded and: [
							  self
								  list: {
										  aValue start.
										  aValue end }
								  equalTo: {
										  another start.
										  another end } ] ] ].
	^ aValue = another
]

{ #category : 'comparing' }
DMNJudgeStandard >> is: aValue in: another [
	"Table 55: another is a range, a list, or a value to be equal to. A list has an answer for every value, as list contains does. Ranges have no order, so that one can only be equal to another."

	(self isList: another) ifTrue: [
			^ (self is: aValue equalTo: another) == true or: [
					  another anySatisfy: [ :each |
							  ((FEELType range includes: each)
								   ifTrue: [ self is: aValue in: each ]
								   ifFalse: [ self is: aValue equalTo: each ]) == true ] ] ].
	(FEELType range includes: another) ifFalse: [ ^ self is: aValue equalTo: another ].
	^ (FEELType range includes: aValue)
		  ifTrue: [ (self is: aValue equalTo: another) == true ifTrue: [ true ] ]
		  ifFalse: [ self is: aValue inRange: another ]
]

{ #category : 'comparing' }
DMNJudgeStandard >> is: aValue inRange: aRange [

	| afterStart beforeEnd |
	aRange operator = '=' ifTrue: [ ^ self is: aValue equalTo: aRange start ].
	aRange operator = '!=' ifTrue: [ ^ self not: (self is: aValue equalTo: aRange end) ].
	afterStart := (aRange start isNil and: [ aRange operator isNotNil ]) or: [
		              self is: aRange start before: aValue orEqual: aRange startIncluded ].
	beforeEnd := (aRange end isNil and: [ aRange operator isNotNil ]) or: [
		             self is: aValue before: aRange end orEqual: aRange endIncluded ].
	^ self both: afterStart and: beforeEnd
]

{ #category : 'comparing' }
DMNJudgeStandard >> isList: aValue [

	^ aValue feelType isList
]

{ #category : 'comparing' }
DMNJudgeStandard >> keyOf: aValue beside: another [
	"Table 54: a number for each value that has an order, or nil. The seconds of a clock have no fraction, as in the test kit, and a duration is taken as it is. Without an offset on one side, only the clocks are compared."

	| type hasClock offset |
	type := aValue feelType.
	type = FEELType date ifTrue: [ ^ aValue daysSinceEpoch ].
	type isDuration ifTrue: [ ^ aValue amount ].
	hasClock := aValue isNotNil and: [ another isNotNil and: [ aValue zone isNil ~= another zone isNil ] ].
	offset := hasClock
		          ifTrue: [ 0 ]
		          ifFalse: [ aValue offset ifNil: [ 0 ] ].
	type = FEELType time ifTrue: [ ^ aValue seconds - offset ].
	^ aValue date daysSinceEpoch * 86400 + aValue time seconds - offset
]

{ #category : 'comparing' }
DMNJudgeStandard >> kindOf: aValue [
	"Two values can be compared when they have the same kind."

	^ aValue feelType class
]

{ #category : 'comparing' }
DMNJudgeStandard >> less: aValue than: another [
	"Table 54: nil when the two have no order."

	| type |
	(aValue isNil or: [ another isNil ]) ifTrue: [ ^ nil ].
	(self kindOf: aValue) = (self kindOf: another) ifFalse: [ ^ nil ].
	type := aValue feelType.
	type = FEELType number ifTrue: [ ^ aValue < another ].
	type = FEELType string ifTrue: [
			^ self
				  codes: (aValue collect: [ :each | each asInteger ] as: Array)
				  before: (another collect: [ :each | each asInteger ] as: Array) ].
	(type isTemporal or: [ type isDuration ]) ifFalse: [ ^ nil ].
	^ (self keyOf: aValue beside: another) < (self keyOf: another beside: aValue)
]

{ #category : 'comparing' }
DMNJudgeStandard >> list: aList equalTo: another [
	"Lists with elements that cannot be compared are not equal."

	aList size = another size ifFalse: [ ^ false ].
	aList with: another do: [ :a :b | (self is: a equalTo: b) == true ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'operations' }
DMNJudgeStandard >> list: aNode in: aFEELScope [

	^ self valuesOf: aNode children in: aFEELScope
]

{ #category : 'functions' }
DMNJudgeStandard >> listContains: someValues [

	(someValues size = 2 and: [ someValues first isNotNil ]) ifFalse: [ ^ self unknown ].
	^ (self listFrom: someValues first) anySatisfy: [ :each | (self is: each equalTo: someValues second) == true ]
]

{ #category : 'operations' }
DMNJudgeStandard >> listFrom: aValue [

	^ (self isList: aValue)
		  ifTrue: [ aValue ]
		  ifFalse: [ { aValue } ]
]

{ #category : 'operations' }
DMNJudgeStandard >> logic: aNode in: aFEELScope [

	| values |
	values := self valuesOf: aNode children in: aFEELScope.
	^ aNode operator = 'and'
		  ifTrue: [ self both: values first and: values second ]
		  ifFalse: [ self either: values first or: values second ]
]

{ #category : 'loops' }
DMNJudgeStandard >> loop: aNode in: aFEELScope [

	| results |
	results := OrderedCollection new.
	(self scopesFor: aNode iterators in: aFEELScope)
		ifNil: [ ^ nil ]
		ifNotNil: [ :scopes |
		scopes do: [ :each | results add: (self valueOf: aNode body in: (each with: 'partial' value: results asArray)) ] ].
	^ results asArray
]

{ #category : 'functions' }
DMNJudgeStandard >> max: someValues [

	^ self extremeOf: someValues by: [ :each :best | self less: best than: each ]
]

{ #category : 'operations' }
DMNJudgeStandard >> member: aName of: aValue [

	aValue ifNil: [ ^ nil ].
	(FEELType context accepts: aValue) ifTrue: [ ^ aValue at: aName ifAbsent: [ nil ] ].
	(FEELType monthsDuration includes: aValue) ifTrue: [
			aName = 'years' ifTrue: [ ^ (aValue amount quo: 12) asDecimal ].
			aName = 'months' ifTrue: [ ^ (aValue amount rem: 12) asDecimal ] ].
	(FEELType daysDuration includes: aValue) ifTrue: [ ^ self part: aName ofSeconds: (aValue amount quo: (10 raisedTo: 9)) ].
	(FEELType range includes: aValue) ifTrue: [
			aName = 'start' ifTrue: [ ^ aValue start ].
			aName = 'end' ifTrue: [ ^ aValue end ].
			aName = 'start included' ifTrue: [ ^ aValue startIncluded ].
			aName = 'end included' ifTrue: [ ^ aValue endIncluded ] ].
	^ self unknown
]

{ #category : 'operations' }
DMNJudgeStandard >> membership: aNode in: aFEELScope [
	"x in (a, b) is x in a or x in b."

	| value |
	value := self valueOf: aNode operand in: aFEELScope.
	^ aNode tests inject: false into: [ :answer :each | self either: answer or: (self does: value pass: each in: aFEELScope) ]
]

{ #category : 'functions' }
DMNJudgeStandard >> min: someValues [

	^ self extremeOf: someValues by: [ :each :best | self less: each than: best ]
]

{ #category : 'functions' }
DMNJudgeStandard >> mode: someValues [
	"Table 75 takes numbers only."

	((someValues size = 1 and: [ someValues first isString ]) or: [ someValues size > 1 and: [ (self areNumbers: someValues) not ] ])
		ifTrue: [ ^ nil ].
	^ self unknown
]

{ #category : 'functions' }
DMNJudgeStandard >> modulo: someValues [
	"Table 76: a - b * floor(a / b)."

	| a b |
	someValues size = 2 ifFalse: [ ^ self unknown ].
	(self areNumbers: someValues) ifFalse: [ ^ self unknown ].
	a := someValues first asTrueFraction.
	b := someValues second asTrueFraction.
	b = 0 ifTrue: [ ^ nil ].
	^ self number: a - (b * (a / b) floor) do: '+' with: 0
]

{ #category : 'operations' }
DMNJudgeStandard >> negation: aNode in: aFEELScope [

	| value |
	value := self valueOf: aNode operand in: aFEELScope.
	(self neverCounts: value) ifTrue: [ ^ nil ].
	(self areNumbers: { value }) ifTrue: [ ^ self number: 0 do: '-' with: value asTrueFraction ].
	value feelType isDuration ifFalse: [ ^ nil ].
	^ value class amount: value amount negated
]

{ #category : 'operations' }
DMNJudgeStandard >> neverCounts: aValue [
	"No operator of numbers takes the value."

	^ aValue isNil or: [
			  aValue feelType = FEELType boolean or: [
				  (self isList: aValue) or: [ (FEELType range includes: aValue) or: [ FEELType context accepts: aValue ] ] ] ]
]

{ #category : 'comparing' }
DMNJudgeStandard >> not: aValue [

	^ aValue ifNotNil: [ aValue not ]
]

{ #category : 'functions' }
DMNJudgeStandard >> number: someValues [
	"What grammar rule 37 writes."

	(someValues size = 1 and: [
		 someValues first isString and: [ someValues first matchesRegex: '-?(\d+(\.\d+)?|\.\d+)([eE][+\-]?\d+)?' ] ]) ifFalse: [
		^ self unknown ].
	^ Decimal fromString: someValues first
]

{ #category : 'operations' }
DMNJudgeStandard >> number: left do: anOperator with: right [
	"Compute without any rounding, and round once at the end."

	| answer |
	anOperator = '/' ifTrue: [ right = 0 ifTrue: [ ^ nil ] ].
	(#( '+' '-' '*' '/' ) includes: anOperator) ifFalse: [ ^ self unknown ].
	answer := left perform: anOperator asSymbol with: right.
	^ answer numerator asDecimal / answer denominator asDecimal
]

{ #category : 'operations' }
DMNJudgeStandard >> openRange: aNode in: aFEELScope [

	| value |
	value := self valueOf: aNode operand in: aFEELScope.
	((#( '=' '!=' ) includes: aNode operator) or: [ (self less: value than: value) isNotNil ]) ifFalse: [ ^ nil ].
	^ FEELRange comparison: aNode operator with: value
]

{ #category : 'operations' }
DMNJudgeStandard >> part: aName ofSeconds: anInteger [
	"Table 64: the parts of a duration of days and time."

	aName = 'days' ifTrue: [ ^ (anInteger quo: 86400) asDecimal ].
	aName = 'hours' ifTrue: [ ^ ((anInteger quo: 3600) rem: 24) asDecimal ].
	aName = 'minutes' ifTrue: [ ^ ((anInteger quo: 60) rem: 60) asDecimal ].
	aName = 'seconds' ifTrue: [ ^ (anInteger rem: 60) asDecimal ].
	^ self unknown
]

{ #category : 'operations' }
DMNJudgeStandard >> path: aNode in: aFEELScope [

	| value |
	value := self valueOf: aNode target in: aFEELScope.
	^ (self isList: value)
		  ifTrue: [ value collect: [ :each | self member: aNode name of: each ] ]
		  ifFalse: [ self member: aNode name of: value ]
]

{ #category : 'loops' }
DMNJudgeStandard >> quantified: aNode in: aFEELScope [
	"Tables 49 and 50: every is a long and, and some a long or."

	| scopes answers |
	scopes := self scopesFor: aNode iterators in: aFEELScope.
	scopes ifNil: [ ^ nil ].
	answers := scopes collect: [ :each | self valueOf: aNode body in: each ].
	^ aNode isEvery
		  ifTrue: [ answers inject: true into: [ :answer :each | self both: answer and: each ] ]
		  ifFalse: [ answers inject: false into: [ :answer :each | self either: answer or: each ] ]
]

{ #category : 'operations' }
DMNJudgeStandard >> range: aNode in: aFEELScope [
	"The first end is not after the last one, and both have the same kind."

	| first last isLess |
	first := self valueOf: aNode first in: aFEELScope.
	last := self valueOf: aNode last in: aFEELScope.
	isLess := self less: last than: first.
	^ isLess == false ifTrue: [
			  FEELRange
				  from: first
				  included: aNode firstIncluded
				  to: last
				  included: aNode lastIncluded ]
]

{ #category : 'functions' }
DMNJudgeStandard >> sameness: someValues [
	"Table 77: the same element of the domain, with the same offset."

	someValues size = 2 ifFalse: [ ^ self unknown ].
	(self kindOf: someValues first) = (self kindOf: someValues second) ifFalse: [ ^ false ].
	(someValues allSatisfy: [ :each | each isNil or: [ (self areNumbers: { each }) or: [ FEELType date includes: each ] ] ])
		ifFalse: [ ^ self unknown ].
	^ someValues first = someValues second
]

{ #category : 'loops' }
DMNJudgeStandard >> scopesFor: someIterators in: aFEELScope [
	"Answer a scope for each choice of values, or nil when one of the iterators has no values."

	| scopes |
	someIterators ifEmpty: [ ^ { aFEELScope } ].
	scopes := OrderedCollection new.
	(self valuesFor: someIterators first in: aFEELScope) ifNil: [ ^ nil ] ifNotNil: [ :values |
			values do: [ :value |
					(self scopesFor: someIterators allButFirst in: (aFEELScope with: someIterators first name value: value))
						ifNil: [ ^ nil ]
						ifNotNil: [ :inner | scopes addAll: inner ] ] ].
	^ scopes
]

{ #category : 'functions' }
DMNJudgeStandard >> sort: aValue by: aFunctionNode in: aFEELScope [
	"Table 80: the function answers a boolean for every pair of elements."

	| list sorted isBefore |
	aValue ifNil: [ ^ nil ].
	list := self listFrom: aValue.
	isBefore := [ :a :b |
		            self
			            valueOf: aFunctionNode body
			            in: ((aFEELScope with: aFunctionNode parameters first value: a) with: aFunctionNode parameters second value: b) ].
	sorted := OrderedCollection new.
	list do: [ :each |
			| index |
			index := sorted size.
			sorted do: [ :other | (isBefore value: each value: other) ifNil: [ ^ nil ] ].
			[ index > 0 and: [ isBefore value: each value: (sorted at: index) ] ] whileTrue: [ index := index - 1 ].
			sorted add: each beforeIndex: index + 1 ].
	^ sorted asArray
]

{ #category : 'functions' }
DMNJudgeStandard >> string: someValues [
	"Table 72. The test kit has the form of a list and of a context."

	someValues size = 1 ifFalse: [ ^ self unknown ].
	someValues first isString ifTrue: [ ^ someValues first ].
	^ someValues first ifNotNil: [ :value | self textInside: value ]
]

{ #category : 'functions' }
DMNJudgeStandard >> stringJoin: someValues [
	"Table 74. Null does not count, and only strings do."

	| list separator |
	(someValues size between: 1 and: 2) ifFalse: [ ^ self unknown ].
	list := someValues first ifNil: [ ^ nil ] ifNotNil: [ :value | self listFrom: value ].
	separator := someValues size = 2
		             ifTrue: [ someValues second ]
		             ifFalse: [ '' ].
	(separator isNil or: [ separator isString ]) ifFalse: [ ^ self unknown ].
	(list allSatisfy: [ :each | each isNil or: [ each isString ] ]) ifFalse: [ ^ nil ].
	^ (separator ifNil: [ '' ]) join: (list copyWithout: nil)
]

{ #category : 'functions' }
DMNJudgeStandard >> sum: someValues [
	"10.3.2.9.4: a list with one number is that number."

	| list |
	list := someValues size = 1
		        ifTrue: [ someValues first ifNil: [ ^ nil ] ifNotNil: [ :value | self listFrom: value ] ]
		        ifFalse: [ someValues ].
	list := list collect: [ :each |
			        ((self isList: each) and: [ each size = 1 ])
				        ifTrue: [ each first ]
				        ifFalse: [ each ] ].
	list ifEmpty: [ ^ nil ].
	(self areNumbers: list) ifFalse: [ ^ self unknown ].
	^ self number: (list inject: 0 into: [ :all :each | all + each asTrueFraction ]) do: '+' with: 0
]

{ #category : 'functions' }
DMNJudgeStandard >> textInside: aValue [

	aValue ifNil: [ ^ 'null' ].
	aValue isString ifTrue: [ ^ '"' , ((aValue copyReplaceAll: '\' with: '\\') copyReplaceAll: '"' with: '\"') , '"' ].
	(self isList: aValue) ifTrue: [ ^ '[' , (', ' join: (aValue collect: [ :each | self textInside: each ])) , ']' ].
	(FEELType context accepts: aValue) ifTrue: [
		^ '{' , (', ' join: (aValue associations collect: [ :each | each key , ': ' , (self textInside: each value) ])) , '}' ].
	(FEELType daysDuration includes: aValue) ifTrue: [ ^ self textOfDuration: aValue amount ].
	^ FEELType textOf: aValue
]

{ #category : 'evaluating' }
DMNJudgeStandard >> textOf: aString [
	"Answer the text of the value as DMNJudge writes it, or nil when I do not know."

	| value |
	value := [ self compute: (FEELParser on: aString) expression in: (FEELScope run: FEELRun new) ]
		         on: NotFound
		         do: [ ^ nil ].
	^ String streamContents: [ :stream | value feelType judge: value on: stream ]
]

{ #category : 'functions' }
DMNJudgeStandard >> textOfDuration: anInteger [
	"The text of a number of nanoseconds, as XML Schema writes a duration of days and time."

	| seconds fraction parts |
	anInteger < 0 ifTrue: [ ^ '-' , (self textOfDuration: anInteger negated) ].
	anInteger = 0 ifTrue: [ ^ 'PT0S' ].
	seconds := anInteger // (10 raisedTo: 9).
	fraction := anInteger \\ (10 raisedTo: 9) printPaddedWith: $0 to: 9.
	parts := {
		         (seconds // 86400 -> 'D').
		         (seconds // 3600 \\ 24 -> 'H').
		         (seconds // 60 \\ 60 -> 'M') }.
	^ String streamContents: [ :stream |
			  stream << $P.
			  parts do: [ :each |
					  each key > 0 ifTrue: [
							  (each value ~= 'D' and: [ (stream contents includes: $T) not ]) ifTrue: [ stream << $T ].
							  stream print: each key.
							  stream << each value ] ].
			  (anInteger \\ (60 * (10 raisedTo: 9))) isZero ifFalse: [
					  (stream contents includes: $T) ifFalse: [ stream << $T ].
					  stream print: seconds \\ 60.
					  (anInteger \\ (10 raisedTo: 9)) isZero ifFalse: [ stream << $. << (fraction trimRight: [ :digit | digit = $0 ]) ].
					  stream << $S ] ]
]

{ #category : 'functions' }
DMNJudgeStandard >> time: someValues [

	someValues size = 1 ifFalse: [ ^ self unknown ].
	(FEELType time includes: someValues first) ifTrue: [ ^ someValues first ].
	(FEELType dateAndTime includes: someValues first) ifTrue: [ ^ someValues first time ].
	^ self unknown
]

{ #category : 'functions' }
DMNJudgeStandard >> union: someValues [

	^ (self concatenate: someValues) ifNotNil: [ :all | self distinctValues: { all } ]
]

{ #category : 'evaluating' }
DMNJudgeStandard >> unknown [

	^ NotFound signal
]

{ #category : 'evaluating' }
DMNJudgeStandard >> valueOf: aNode in: aFEELScope [
	"What I do not know comes from the library."

	^ [ self compute: aNode in: aFEELScope ]
		  on: NotFound
		  do: [ aNode valueIn: aFEELScope ]
]

{ #category : 'loops' }
DMNJudgeStandard >> valuesFor: anIterator in: aFEELScope [

	| values first last |
	values := self valuesOf: anIterator children in: aFEELScope.
	first := values first.
	values size = 2 ifTrue: [ ^ self valuesFrom: first to: values last ].
	first ifNil: [ ^ nil ].
	(FEELType range includes: first) ifFalse: [ ^ self listFrom: first ].
	(self less: first end than: first start) == true ifTrue: [ ^ nil ].
	last := first.
	^ (self valuesFrom: first start to: first end) ifNotNil: [ :all | all select: [ :each | (self is: each inRange: last) == true ] ]
]

{ #category : 'loops' }
DMNJudgeStandard >> valuesFrom: aValue to: another [
	"10.3.2.7: whole steps up or down."

	| distance |
	((self kindOf: aValue) = (self kindOf: another) and: [ (self areNumbers: { aValue }) or: [ FEELType date includes: aValue ] ])
		ifFalse: [ ^ nil ].
	(FEELType date includes: aValue) ifTrue: [
		^ (self integersFrom: aValue daysSinceEpoch to: another daysSinceEpoch) collect: [ :each | FEELDate daysSinceEpoch: each ] ].
	distance := another asTrueFraction - aValue asTrueFraction.
	^ (self integersFrom: 0 to: distance truncated) collect: [ :each | self number: aValue asTrueFraction do: '+' with: each ]
]

{ #category : 'evaluating' }
DMNJudgeStandard >> valuesOf: someNodes in: aFEELScope [

	^ someNodes collect: [ :each | self valueOf: each in: aFEELScope ] as: Array
]
