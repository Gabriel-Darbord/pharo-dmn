"
I compare 5,000 random expressions with Apache KIE, when the environment variable DMN_JUDGE names the script judge/run.sh of this repository. Prepare the script before, which needs Java 17 and Maven:

	judge/run.sh prepare
	DMN_JUDGE=$PWD/judge/run.sh pharo Pharo.image

Without the variable I only test the comparison itself.
"
Class {
	#name : 'DMNJudgeTest',
	#superclass : 'TestCase',
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'private' }
DMNJudgeTest >> assertStandardOf: anExpression gives: aText [
	"Answer whether the standard, computed again, knows the expression."

	| text |
	text := DMNJudgeStandard new textOf: anExpression.
	text ifNil: [ ^ false ].
	self assert: text = aText description: [
			'{1} gives {2}, and must give {3}' format: {
					anExpression.
					aText.
					text } ].
	^ true
]

{ #category : 'running' }
DMNJudgeTest >> defaultTimeLimit [
	"I evaluate many expressions, and the computers of the checks are slow."

	^ 2 minutes
]

{ #category : 'private' }
DMNJudgeTest >> reasonFor: anExpression mine: aText other: anotherText [

	^ (DMNJudgeDifference new
		   setExpression: anExpression mine: aText other: anotherText;
		   yourself) reason
]

{ #category : 'tests' }
DMNJudgeTest >> testAMissingValueIsAnError [

	| judge |
	judge := DMNJudge new.
	judge makeExpressions: 10 seed: 1.
	self
		should: [ judge readOthers: judge mine allButLast ]
		raise: Error
		whoseDescriptionIncludes: 'values for'
		description: 'It says how many'
]

{ #category : 'tests' }
DMNJudgeTest >> testARightValueHasItsReason [

	#( 'max([true])' 'null' 'true' #leastWithoutOrder '{a: decimal(10, 2), b: string(a)}' '{"a": 10, "b": "10"}'
	   '{"a": 10, "b": "10.00"}' #textOfNumbersAndLists 'get entries({y: 1, a: 2}).key' '["y", "a"]' '["a", "y"]' #orderOfEntries
	   'sort([1, null], function(x, y) x < y)' 'null' '[null, 1]' #sortWithoutAnswer 'duration("PT1S") * 0.5'
	   'seconds 0.5' 'seconds 0' #fractionOfSecond 'string(@"-PT0.1S")' '"-PT0.1S"' '"-PT1.9S"' #fractionBelowZero )
		groupsOf: 4
		atATimeDo: [ :expression :mine :other :selector |
			self assert: (self reasonFor: expression mine: mine other: other) selector equals: selector ]
]

{ #category : 'tests' }
DMNJudgeTest >> testAWrongValueHasNoReason [
	"The other engine is right in these, and differs in the same way where this project is right."

	#( 'string(@"-PT0.1S")' '"-PT1.9S"' '"-PT0.1S"' '@"PT0.9S" > @"PT0.1S"' 'false' 'true' 'max(1, 2)' 'null' '2' 'min([true])'
	   'false' 'true' 'sort([2, 1], function(x, y) x < y)' 'null' '[1, 2]' 'get entries({a: 1})' '[]' '[{"key": "a", "value": 1}]'
	   'meets([1..2], [2..3])' 'null' 'true' '(some x in [1, 2] satisfies x > 1)' 'null' 'true' '1 in (1, null)' 'null' 'true' 'string([1, 2])'
	   '"[12]"' '"[ 1, 2 ]"' 'duration("PT1S") * 0.5' 'seconds 0.25' 'seconds 0' '[1, 2][item > 1]' '[]' 'null' )
		groupsOf: 3
		atATimeDo: [ :expression :mine :other | self assert: (self reasonFor: expression mine: mine other: other) equals: nil ]
]

{ #category : 'tests' }
DMNJudgeTest >> testAWrongValueIsFound [
	"One wrong value gives one difference, which no reason explains."

	| judge others index |
	judge := DMNJudge new.
	judge makeExpressions: 100 seed: 1.
	others := judge mine copy.
	index := others indexOf: 'true'.
	others at: index put: '"another"'.
	judge readOthers: others.
	self assert: judge unexplained size equals: 1.
	self assert: judge unexplained first mine equals: 'true'
]

{ #category : 'tests' }
DMNJudgeTest >> testEveryReasonNamesAPlaceInTheStandard [

	DMNJudgeReason all do: [ :each |
		self
			assert: (#( 'Table ' 'Grammar rule' '10.' '7.' ) anySatisfy: [ :start | each text beginsWith: start ])
			description: each text ]
]

{ #category : 'tests' }
DMNJudgeTest >> testNoDifference [

	| judge |
	judge := DMNJudge new.
	judge makeExpressions: 100 seed: 1.
	judge readOthers: judge mine.
	self assertEmpty: judge differences
]

{ #category : 'tests' }
DMNJudgeTest >> testRandomExpressions [
	"Both engines give the same values, or the standard settles which one is right."

	| command judge |
	command := OSEnvironment current at: 'DMN_JUDGE' ifAbsent: [ ^ self skip ].
	self timeLimit: 10 minutes.
	judge := DMNJudge new.
	judge makeExpressions: 5000 seed: 20240110.
	judge runOther: command.
	self assertEmpty: judge unexplained
]

{ #category : 'tests' }
DMNJudgeTest >> testTheStandardComputedAgain [
	"Without the other engine, a DMNJudgeStandard still knows what is right for most expressions."

	| judge known |
	judge := DMNJudge new.
	judge makeExpressions: 5000 seed: 20240110.
	known := 0.
	judge expressions
		with: judge mine
		do: [ :expression :value | (self assertStandardOf: expression gives: value) ifTrue: [ known := known + 1 ] ].
	self assert: known * 2 > judge expressions size
]

{ #category : 'tests' }
DMNJudgeTest >> testTheStandardOfEachRangeFunction [
	"Ranges with one end and with two, open and closed, and points before, at, between and after the ends."

	| values judge |
	values := #( '1' '2' '2.5' '3' '4' 'null' '(< 2)' '(<= 2)' '(> 2)' '(>= 2)' '[1..3]' '(1..3)' '[1..3)' '(1..3]' '[2..3]' '(2..3)'
	             '[1..2]' '[1..2)' '[2..2]' '[3..4]' '(3..4]' ).
	judge := DMNJudge new.
	DMNJudgeStandard rangeFormulas keysDo: [ :name |
			values do: [ :first |
					values do: [ :second |
							| expression |
							expression := '{1}({2}, {3})' format: {
									              name.
									              first.
									              second }.
							self assert: (self assertStandardOf: expression gives: (judge valueOf: expression)) ] ] ]
]
