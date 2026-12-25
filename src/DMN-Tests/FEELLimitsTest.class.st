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
FEELLimitsTest >> testALargePowerIsNoWork [

	self assert: (FEEL evaluate: '9 ** 999999999999') equals: nil.
	self assert: (FEEL evaluate: '10 ** 6000 > 1')
]

{ #category : 'tests' }
FEELLimitsTest >> testALongLoopIsStopped [

	self assertStopped: 'count(for i in 1..1000000000 return i)'.
	self assertStopped: 'some i in 1..1000000000 satisfies i < 0'.
	self assertStopped: 'count(for i in 1..1000, j in 1..1000 return i)'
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
