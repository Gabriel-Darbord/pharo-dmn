"
I test functions: the ones of the library, those that an expression defines, and those that the host adds.
"
Class {
	#name : 'FEELFunctionTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'helpers' }
FEELFunctionTest >> call: aBlock [

	^ (FEEL expression: 'own()')
		  at: 'own' put: (FEELFunction named: 'own' parameters: #(  ) do: aBlock);
		  yourself
]

{ #category : 'tests' }
FEELFunctionTest >> testAFunctionCanBeCalledFromPharo [

	| function |
	function := FEEL evaluate: 'function(a: number, b: number) a * b'.
	self assert: (function valueWithArguments: #( 3 4 )) equals: 12
]

{ #category : 'tests' }
FEELFunctionTest >> testAFunctionOfJavaDoesNotRun [

	self
		assertReasonOf:
		(FEEL expression: '{f: function(x) external {java: {class: "java.lang.Math", method signature: "cos(double)"}}, r: f(1)}.r')
		hasText: 'external'
]

{ #category : 'tests' }
FEELFunctionTest >> testAFunctionOfTheHost [

	self
		assert: (FEEL
				 evaluate: 'reverse text("abc") + "!"'
				 with: { ('reverse text' -> (FEELFunction named: 'reverse text' parameters: #( 'text' ) do: [ :text | text reversed ])) })
		equals: 'cba!'
]

{ #category : 'tests' }
FEELFunctionTest >> testAFunctionOfTheHostWithTypes [

	| expression called |
	called := false.
	expression := FEEL expression: 'twice("a")'.
	expression at: 'twice' put: (FEELFunction
			 named: 'twice'
			 parameters: #( 'n' )
			 types: { FEELType number }
			 do: [ :n |
					 called := true.
					 n * 2 ]).
	self assertReasonOf: expression hasText: 'number'.
	self deny: called
]

{ #category : 'tests' }
FEELFunctionTest >> testAWrongArgumentHasAReason [

	self assertReasonOf: (FEEL expression: 'upper case(12)') hasText: 'string'
]

{ #category : 'tests' }
FEELFunctionTest >> testFailureOfAnOwnFunction [
	"A failure and a wrong division give null. Another error is a bug of the program, which must see it."

	self assertReasonOf: (self call: [ FEELFailure signal: 'The shop is closed' ]) hasText: 'The shop is closed'.
	self assertReasonOf: (self call: [ 1 / 0 ]) hasText: 'ZeroDivide'.
	self should: [ (self call: [ nil foo ]) value ] raise: MessageNotUnderstood
]

{ #category : 'tests' }
FEELFunctionTest >> testNamedArguments [

	self assert: (FEEL evaluate: 'substring(start position: 2, string: "hello")') equals: 'ello'.
	self assert: (FEEL evaluate: '{f: function(a, b) a - b, r: f(b: 1, a: 5)}.r') equals: 4
]

{ #category : 'tests' }
FEELFunctionTest >> testNumbersWithAHugeExponent [
	"No Integer holds them, and this is no error."

	self assert: 'odd(1e999999999)' gives: false.
	self assert: 'even(1e999999999)' gives: true.
	self assert: 'substring("abc", 2, 1e999999999)' gives: 'bc'.
	self assert: 'modulo(7, 1e999999999)' gives: 7.
	self assertReasonOf: (FEEL expression: 'modulo(1e999999999, 7)') hasText: 'has too many digits'.
	self assertReasonOf: (FEEL expression: 'substring("abc", 1e999999999)') hasText: 'There is no position 1E+999999999 among 3'.
	self assertReasonOf: (FEEL expression: 'date(1e999999999, 1, 1)') hasText: 'There is no day'.
	self assertReasonOf: (FEEL expression: 'time(1, 1, 1e999000)') hasText: 'There is no time 1:1:1E+999000'.
	self assertReasonOf: (FEEL expression: 'decimal(1, 1e999999999)') hasText: 'The scale is'.
	self assertReasonOf: (FEEL expression: 'duration("P1D") * 1e999000') hasText: 'The duration is too long'
]

{ #category : 'tests' }
FEELFunctionTest >> testOnlyAWholeArgumentIsTakenOutOfItsList [

	self assert: (FEEL evaluate: 'sum([1])') equals: 1.
	self assert: (FEEL evaluate: 'sum(1, [2])') equals: 3.
	self assert: (FEEL evaluate: 'concatenate([1], 2)') equals: #( 1 2 ) asFEELValue.
	self assert: (FEEL evaluate: 'upper case(["a"])') equals: 'A'.
	self assertReasonOf: (FEEL expression: 'sum([1, [2]])') hasText: 'number'
]

{ #category : 'tests' }
FEELFunctionTest >> testSortTakesAFunction [

	self assert: (FEEL evaluate: 'sort([3, 1, 2], function(a, b) a > b)') equals: #( 3 2 1 ) asFEELValue
]

{ #category : 'tests' }
FEELFunctionTest >> testStringJoinKeepsEmptyStrings [

	self assert: (FEEL evaluate: 'string join(["", "a", "", "b"], "-")') equals: '-a--b'
]

{ #category : 'tests' }
FEELFunctionTest >> testTypeOfAFunctionWithSeveralSignatures [
	"abs takes a number or a duration, so it may stand for a function of either."

	self assert: (FEEL evaluate: 'abs instance of function<number> -> number').
	self assert: (FEEL evaluate: 'abs instance of function<years and months duration> -> years and months duration').
	self deny: (FEEL evaluate: 'abs instance of function<string> -> number')
]
