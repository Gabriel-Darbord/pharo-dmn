"
I am an expression that has another value in the other engine.

I answer what a DMNJudgeReason asks to know about the expression: its outermost operation, and the values of the parts of it.

Instance Variables
	expression: a text of FEEL
	mine: the value here
	other: the value in the other engine
	node: the FEELNode of the expression, made when somebody asks for it
	scope: a FEELScope to evaluate the parts in
"
Class {
	#name : 'DMNJudgeDifference',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'mine',
		'other',
		'node',
		'scope'
	],
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'testing' }
DMNJudgeDifference >> differsOnlyInNumbers [
	"Say whether the two texts differ in their numbers only."

	^ (self withoutNumbers: mine) = (self withoutNumbers: other)
]

{ #category : 'accessing' }
DMNJudgeDifference >> expression [

	^ expression
]

{ #category : 'testing' }
DMNJudgeDifference >> greatestDistance [
	"Answer how far a number of my text is from the one at the same place in the other text, at most."

	^ ((self numbersIn: mine) with: (self numbersIn: other) collect: [ :a :b | (a - b) abs ]) max
]

{ #category : 'testing' }
DMNJudgeDifference >> hasDuration [

	self node allNodesDo: [ :each | (FEELType daysDuration includes: (self valueOf: each)) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasEmptyLoop [

	self node allNodesDo: [ :each | ((each isKindOf: FEELForNode) and: [ (self valueOf: each) = #(  ) ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasEntriesInOtherOrder [
	"Say whether the entries of a context are in my value, or one of them is, and in the value of the other engine too, but in another place."

	| texts |
	(mine = 'null' or: [ self hasSameTextWithoutLayout ]) ifTrue: [ ^ false ].
	self hasSameTextWithoutOrder ifTrue: [ ^ expression includes: ${ ].
	self node allNodesDo: [ :each |
			((each isKindOf: FEELInvocationNode) and: [ each function text = 'get entries' ]) ifTrue: [
					texts := (self valueOf: each) ifNil: [ #(  ) ] ifNotNil: [ :entries | entries collect: [ :entry | self textsOf: entry ] ].
					(texts size > 1 and: [
							 {
								 mine.
								 other } allSatisfy: [ :text | texts anySatisfy: [ :some | some includes: text ] ] ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasFilterThat: aBlock [
	"Say whether the block answers true for the node of a filter."

	self node allNodesDo: [ :each | ((each isKindOf: FEELFilterNode) and: [ aBlock value: each ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasFractionOfSecond [

	self node allNodesDo: [ :each |
			| value |
			value := self valueOf: each.
			((FEELType daysDuration includes: value) and: [ (value amount \\ (10 raisedTo: 9)) isZero not ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasLongDuration [
	"Say whether my value, or that of a part, has a duration of more seconds or months than an integer of 32 bits holds."

	((#( 'seconds ' 'months ' ) anySatisfy: [ :each | mine includesSubstring: each ]) and: [
		 (self numbersIn: mine) anySatisfy: [ :each | each abs > (2 raisedTo: 31) ] ]) ifTrue: [ ^ true ].
	self node allNodesDo: [ :each |
			| value |
			value := self valueOf: each.
			((FEELType daysDuration includes: value) and: [ value amount abs > ((2 raisedTo: 31) * (10 raisedTo: 9)) ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasMembershipBesideOperator [
	"Say whether an in stands beside another operator that binds less, or as much."

	self node allNodesDo: [ :each |
			((each isKindOf: FEELBinaryNode) and: [ each children anySatisfy: [ :child | child isKindOf: FEELMembershipNode ] ]) ifTrue: [
				^ true ].
			((each isKindOf: FEELMembershipNode) and: [ each children anySatisfy: [ :child | child isKindOf: FEELComparisonNode ] ])
				ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasMixedOffsets [
	"Say whether some of the times inside of me have an offset and others have none."

	| zones |
	zones := OrderedCollection new.
	self node allNodesDo: [ :each |
			| value |
			value := self valueOf: each.
			({
				 FEELType time.
				 FEELType dateAndTime } anySatisfy: [ :type | type includes: value ]) ifTrue: [ zones add: value zone ] ].
	^ (zones includes: nil) and: [ zones anySatisfy: [ :each | each isNotNil ] ]
]

{ #category : 'testing' }
DMNJudgeDifference >> hasNullPart [

	^ self partValues includes: nil
]

{ #category : 'testing' }
DMNJudgeDifference >> hasPathTo: someNames [

	self node allNodesDo: [ :each | ((each isKindOf: FEELPathNode) and: [ someNames includes: each name ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> hasRangeWithoutEnd [

	^ self partValues anySatisfy: [ :each | (FEELType range includes: each) and: [ each start isNil or: [ each end isNil ] ] ]
]

{ #category : 'testing' }
DMNJudgeDifference >> hasSameTextWithoutLayout [

	^ (self plain: mine) = (self plain: other)
]

{ #category : 'testing' }
DMNJudgeDifference >> hasSameTextWithoutOrder [
	"The same signs in another order."

	^ (self plain: mine) sorted = (self plain: other) sorted
]

{ #category : 'testing' }
DMNJudgeDifference >> isA: aNodeClass [

	^ self node isKindOf: aNodeClass
]

{ #category : 'testing' }
DMNJudgeDifference >> isArithmetic [

	^ self isA: FEELArithmeticNode
]

{ #category : 'testing' }
DMNJudgeDifference >> isCallOf: someNames [

	^ (self isA: FEELInvocationNode) and: [ someNames includes: self node function text ]
]

{ #category : 'testing' }
DMNJudgeDifference >> isFilter [

	^ self isA: FEELFilterNode
]

{ #category : 'testing' }
DMNJudgeDifference >> isMembership [

	^ self isA: FEELMembershipNode
]

{ #category : 'testing' }
DMNJudgeDifference >> isOnInstanceOf [
	"Say whether an operator works on the answer of an instance of."

	self node allNodesDo: [ :each |
			(((each isKindOf: FEELBinaryNode) or: [ each isKindOf: FEELNegationNode ]) and: [
				 each children anySatisfy: [ :child | child isKindOf: FEELInstanceOfNode ] ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
DMNJudgeDifference >> isQuantified [

	^ self isA: FEELQuantifiedNode
]

{ #category : 'testing' }
DMNJudgeDifference >> isRange [

	^ self node isRange
]

{ #category : 'testing' }
DMNJudgeDifference >> isReal [
	"An expression that cannot be read has no value, as one that gives null."

	^ (self valueIn: mine) ~= (self valueIn: other)
]

{ #category : 'testing' }
DMNJudgeDifference >> isRight [
	"Say whether my value is the one that the standard gives, computed in another way. A reason only says why the other engine may differ, so without this a fault of this project would find a reason too."

	^ (DMNJudgeStandard new textOf: expression) = mine
]

{ #category : 'testing' }
DMNJudgeDifference >> isSameWithNullFor: someTexts [
	"Say whether the other engine has one of the texts, such as false, where this one has null."

	^ mine ~= other and: [
			  (mine includesSubstring: 'null') and: [
					  someTexts anySatisfy: [ :each |
							  (other copyReplaceAll: each with: 'null') = (mine copyReplaceAll: each with: 'null') or: [
								  (other copyReplaceAll: each with: 'null') = mine ] ] ] ]
]

{ #category : 'testing' }
DMNJudgeDifference >> isSameWithoutDuplicates [
	"Say whether the two texts have the same numbers when each counts once."

	^ (self numbersIn: mine) asSet = (self numbersIn: other) asSet
]

{ #category : 'testing' }
DMNJudgeDifference >> isSameWithoutFractionOfSecond [
	"Every number in the two texts differs by one second at most. A time counts as its seconds, and midnight comes after the last one."

	| numbers others |
	(self withoutNumbers: mine) = (self withoutNumbers: other) ifFalse: [ ^ false ].
	numbers := self numbersIn: mine.
	others := self numbersIn: other.
	^ (numbers with: others collect: [ :a :b | (a - b) abs \\ 86400 ]) allSatisfy: [ :each | each <= 1 or: [ each >= 86399 ] ]
]

{ #category : 'accessing' }
DMNJudgeDifference >> mine [

	^ mine
]

{ #category : 'accessing' }
DMNJudgeDifference >> node [

	^ node ifNil: [ node := (FEELParser on: expression) expression ]
]

{ #category : 'private' }
DMNJudgeDifference >> numberPattern [

	^ '-?\d*\.?\d+(E[+\-]?\d+)?'
]

{ #category : 'private' }
DMNJudgeDifference >> numbersIn: aString [

	^ ((aString copyWithRegex: self timePattern matchesTranslatedUsing: [ :each | (self secondsIn: each) asString ])
		   allRegexMatches: self numberPattern) collect: [ :each | Decimal fromString: each ]
]

{ #category : 'accessing' }
DMNJudgeDifference >> other [

	^ other
]

{ #category : 'accessing' }
DMNJudgeDifference >> partValues [

	^ self parts collect: [ :each | self valueOf: each ]
]

{ #category : 'accessing' }
DMNJudgeDifference >> parts [
	"Answer the nodes that the outermost operation works on."

	self isMembership ifTrue: [ ^ { self node operand } , (self node tests collect: [ :each | each expression ]) ].
	^ (self isA: FEELInvocationNode)
		  ifTrue: [ self node arguments ]
		  ifFalse: [ self node children ]
]

{ #category : 'private' }
DMNJudgeDifference >> plain: aString [
	"Leave out what only the layout of string() adds: spaces beside brackets and before a colon, the quotes in a list and the zeros at the end of numbers."

	| text |
	text := (aString copyReplaceAll: ' .. ' with: '..') copyReplaceAll: '..' with: '#'.
	#( '( ' '(' ' )' ')' '[ ' '[' ' ]' ']' '{ ' '{' ' }' '}' ' : ' ': ' '\\\"' '' '\"' '' ) pairsDo: [ :old :new |
		text := text copyReplaceAll: old with: new ].
	^ text copyWithRegex: self numberPattern matchesTranslatedUsing: [ :each | FEELType textOf: (Decimal fromString: each) ]
]

{ #category : 'printing' }
DMNJudgeDifference >> printOn: aStream [

	aStream << expression << '   here: ' << mine << '   there: ' << other
]

{ #category : 'accessing' }
DMNJudgeDifference >> reason [
	"Answer the DMNJudgeReason that explains me, or nil. Nothing explains an expression that this project cannot read, and nothing a value that the standard does not give."

	(mine = '!' or: [ self isRight not ]) ifTrue: [ ^ nil ].
	^ DMNJudgeReason all detect: [ :each | each explains: self ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DMNJudgeDifference >> scope [

	^ scope ifNil: [ scope := FEELScope run: FEELRun new ]
]

{ #category : 'private' }
DMNJudgeDifference >> secondsIn: aString [

	| parts |
	parts := aString substrings: ':'.
	^ parts first asNumber * 60 + parts second asNumber * 60 + parts third asNumber
]

{ #category : 'initialization' }
DMNJudgeDifference >> setExpression: aString mine: aText other: anotherText [

	expression := aString.
	mine := aText.
	other := anotherText
]

{ #category : 'private' }
DMNJudgeDifference >> textsOf: anEntry [
	"The texts of an entry, its key and its value."

	^ { anEntry } , anEntry values collect: [ :each | String streamContents: [ :stream | each feelType judge: each on: stream ] ]
]

{ #category : 'private' }
DMNJudgeDifference >> timePattern [
	"A colon outside of square brackets would start the name of a predicate."

	^ '\d\d[:]\d\d[:]\d\d(\.\d+)?'
]

{ #category : 'private' }
DMNJudgeDifference >> valueIn: aString [
	"An error is no value, as null is."

	^ (aString beginsWith: '!')
		  ifTrue: [ 'null' ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
DMNJudgeDifference >> valueOf: aNode [
	"A part with a variable has no value here, and neither has a test or the head of a loop."

	^ ((aNode isKindOf: FEELIterator) or: [ aNode isKindOf: FEELTest ]) ifFalse: [ aNode valueIn: self scope ]
]

{ #category : 'private' }
DMNJudgeDifference >> withoutNumbers: aString [

	^ (aString copyWithRegex: self timePattern matchesTranslatedUsing: [ :each | '#' ])
		  copyWithRegex: self numberPattern
		  matchesTranslatedUsing: [ :each | '#' ]
]
