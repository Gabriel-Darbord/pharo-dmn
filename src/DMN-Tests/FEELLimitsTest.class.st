"
I test that an expression that takes too long, goes too deep or asks for too much memory is stopped.
"
Class {
	#name : 'FEELLimitsTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELLimitsTest >> assertStopped: aString [

	| expression |
	expression := FEEL expression: aString.
	expression limits steps: 100000.
	self should: [ expression value ] raise: FEELLimitExceeded
]

{ #category : 'tests' }
FEELLimitsTest >> testADeepTextIsNoCrash [

	| depth |
	depth := 100000.
	self should: [ FEEL evaluate: (String new: depth withAll: $() , '1' , (String new: depth withAll: $)) ] raise: FEELSyntaxError
]

{ #category : 'tests' }
FEELLimitsTest >> testAGrowingListIsStopped [

	self assertStopped: '(for i in 1..1000 return if i = 1 then [1] else concatenate(partial[-1], partial[-1]))[-1]'.
	self assertStopped: '(for i in 1..1000 return if i = 1 then [1] else flatten([partial[-1], partial[-1]]))[-1]'
]

{ #category : 'tests' }
FEELLimitsTest >> testAGrowingStringIsStopped [

	self assertStopped: '(for i in 1..1000 return if i = 1 then "xxxxxxxxxx" else partial[-1] + partial[-1])[-1]'
]

{ #category : 'tests' }
FEELLimitsTest >> testALargeListIsStoppedBeforeItIsMade [

	self assertStopped: '{a: for i in 1..10000 return i, b: for i in 1..10000 return a, r: count(flatten(b))}.r'
]

{ #category : 'tests' }
FEELLimitsTest >> testALargePowerIsNoWork [

	self assert: (FEEL evaluate: '9 ** 999999999999') equals: nil.
	self assert: (FEEL evaluate: '10 ** 6000 > 1')
]

{ #category : 'tests' }
FEELLimitsTest >> testAListThatSharesItsPartsIsStopped [
	"Each entry holds the one before it twice, so that a short text makes a list of a million million numbers."

	| entries |
	entries := ', ' join: ((1 to: 40) collect: [ :each |
				            'x{1}: [x{2}, x{2}]' format: {
						            each.
						            (each - 1) } ]).
	#( 'flatten(x40)' 'flatten(x40)[1]' 'string(x40)' 'x40 = [x39, x39]' 'distinct values([x40, x40])' 'list contains([x40], [x39, x39])'
	   'index of([x40], [x39, x39])' 'x40 in ([x39, x39])' '{a: x40} = {a: [x39, x39]}' 'string({a: x40})' ) do: [ :each |
		self assertStopped: '{x0: [1, 2], ' , entries , ', r: ' , each , '}.r' ].
	self assert: '{x0: [1, 2], ' , entries , ', r: count(reverse(x40))}.r' gives: 2
]

{ #category : 'tests' }
FEELLimitsTest >> testALongLoopIsStopped [

	self assertStopped: 'count(for i in 1..1000000000 return i)'.
	self assertStopped: 'some i in 1..1000000000 satisfies i < 0'.
	self assertStopped: 'count(for i in 1..1000, j in 1..1000 return i)'
]

{ #category : 'tests' }
FEELLimitsTest >> testALongTextIsReadInAShortTime [
	"The type of each part is found once."

	#( '$ + 1' '(if true then $ else 1)' '{a: $}.a' ) do: [ :form |
			| text |
			text := (1 to: 60) inject: '1' into: [ :inner :each | form copyReplaceAll: '$' with: inner ].
			self deny: (FEEL evaluate: '{r: ' , text , '}.r') isNil ]
]

{ #category : 'tests' }
FEELLimitsTest >> testAPatternThatTriesTooMuchIsStopped [

	self assertStopped: 'matches("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaab", "^(a+)+$")'
]

{ #category : 'tests' }
FEELLimitsTest >> testAnEndlessCallIsStopped [

	self assertStopped: '{f: function(n) f(n + 1), r: f(1)}.r'.
	self assertStopped: '{f: function(n) f(n) + f(n), r: f(1)}.r'
]
