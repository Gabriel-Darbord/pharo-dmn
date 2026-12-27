"
I test that DMNAnalysis finds the faults of a decision table, no more and no less. The random tables are compared with the result of trying all combinations of a small set of values.
"
Class {
	#name : 'DMNAnalysisTest',
	#superclass : 'TestCase',
	#category : 'DMN-Tests-Analysis',
	#package : 'DMN-Tests',
	#tag : 'Analysis'
}

{ #category : 'asserting' }
DMNAnalysisTest >> assert: aTable faults: someTexts doubts: otherTexts [

	| analysis |
	analysis := aTable analysis.
	self assertCollection: (analysis faults collect: [ :each | each text ] as: Array) equals: someTexts.
	self assertCollection: (analysis doubts collect: [ :each | each text ] as: Array) equals: otherTexts
]

{ #category : 'private' }
DMNAnalysisTest >> combinationsOf: someCollections after: someValues do: aBlock [

	someCollections ifEmpty: [ ^ aBlock value: someValues ].
	someCollections first do: [ :each |
		self combinationsOf: someCollections allButFirst after: (someValues copyWith: each) do: aBlock ]
]

{ #category : 'private' }
DMNAnalysisTest >> combinationsOf: someCollections do: aBlock [

	self combinationsOf: someCollections after: #(  ) do: aBlock
]

{ #category : 'asserting' }
DMNAnalysisTest >> compareWithAllCombinations: aDMNRandomTable number: anInteger [

	| analysis runs gaps overlaps |
	analysis := aDMNRandomTable table analysis.
	aDMNRandomTable isOpen ifFalse: [
			self
				assert: analysis doubts isEmpty
				description: [ self describe: aDMNRandomTable number: anInteger problem: analysis doubts first text ] ].
	runs := self runAllCombinationsOf: aDMNRandomTable.
	gaps := analysis gaps collect: [ :each | self inputsOf: each among: aDMNRandomTable ] as: Array.
	overlaps := analysis overlaps
		            collect: [ :each | (each rules collect: [ :rule | rule number ]) -> (self inputsOf: each among: aDMNRandomTable) ]
		            as: Array.
	runs do: [ :run |
			| problem |
			problem := (self problemOfGaps: gaps in: run) ifNil: [
				           self problemOfOverlaps: overlaps in: run policy: aDMNRandomTable table hitPolicy name ].
			(problem isNotNil and: [ (problem beginsWith: 'missed') and: [ analysis doubts isNotEmpty ] ]) ifTrue: [ problem := nil ].
			self assert: problem isNil description: [ self describe: aDMNRandomTable number: anInteger problem: problem ] ]
]

{ #category : 'accessing' }
DMNAnalysisTest >> defaultTimeLimit [
	"I do much work, and the computers of the checks are slow."

	^ 5 minutes
]

{ #category : 'private' }
DMNAnalysisTest >> describe: aDMNRandomTable number: anInteger problem: aString [

	^ String streamContents: [ :stream |
			  stream << 'Table ' << anInteger printString << ', ' << aDMNRandomTable table hitPolicy name << ': ' << aString.
			  aDMNRandomTable table inputs do: [ :each |
				  stream cr << each heading << ' ' << each typeName << ' ' << (each values ifNil: [ '' ]) ].
			  aDMNRandomTable table rules do: [ :each |
					  stream cr << each number printString << ': '.
					  each conditions , (each results collect: [ :result | result text ])
						  do: [ :cell | stream << cell ]
						  separatedBy: [ stream << ' | ' ] ] ]
]

{ #category : 'private' }
DMNAnalysisTest >> inputs: someValues belongTo: someCollections [

	someValues with: someCollections do: [ :value :allowed | (allowed includes: value) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
DMNAnalysisTest >> inputsOf: aDMNFault among: aDMNRandomTable [
	"For each input the values that belong to the cases of the fault."

	^ aDMNRandomTable table inputs asArray with: aDMNRandomTable values collect: [ :input :values |
			  | table |
			  table := DMNDecisionTable new
				           input: input plainName type: input typeName;
				           output: 'Result';
				           rule: { (aDMNFault cases detect: [ :each | each key = input heading ] ifNone: [ nil -> '-' ]) value }
				           gives: #( '1' );
				           yourself.
			  values select: [ :each | (table runWith: { (input plainName -> each) }) matches isNotEmpty ] ]
]

{ #category : 'asserting' }
DMNAnalysisTest >> problemOfGaps: someGaps in: aDMNTableResult [

	| isUncovered isFound |
	isUncovered := aDMNTableResult matches isEmpty.
	isFound := someGaps anySatisfy: [ :each | self inputs: aDMNTableResult inputs belongTo: each ].
	isUncovered = isFound ifTrue: [ ^ nil ].
	^ (isUncovered
		   ifTrue: [ 'missed gap at ' ]
		   ifFalse: [ 'invented gap at ' ]) , aDMNTableResult inputs printString
]

{ #category : 'asserting' }
DMNAnalysisTest >> problemOfOverlaps: someOverlaps in: aDMNTableResult policy: aString [

	| pairs found |
	pairs := Set new.
	aDMNTableResult matches asArray combinations: 2 atATimeDo: [ :pair |
			(aString = 'UNIQUE' or: [ pair first value ~= pair second value ]) ifTrue: [
				pairs add: (pair collect: [ :each | each rule number ]) ] ].
	found := (someOverlaps select: [ :each | self inputs: aDMNTableResult inputs belongTo: each value ])
		         collect: [ :each | each key ]
		         as: Set.
	pairs = found ifTrue: [ ^ nil ].
	^ ((found difference: pairs) isEmpty
		   ifTrue: [ 'missed overlap at ' ]
		   ifFalse: [ 'invented overlap at ' ]) , aDMNTableResult inputs printString
]

{ #category : 'private' }
DMNAnalysisTest >> runAllCombinationsOf: aDMNRandomTable [
	"Answer a DMNTableResult for each combination of values that the inputs allow."

	| results table |
	results := OrderedCollection new.
	table := aDMNRandomTable table.
	table compileFor: (Dictionary with: 'limit' -> 3).
	self combinationsOf: aDMNRandomTable values do: [ :values |
			| run result bindings |
			bindings := OrderedDictionary with: 'limit' -> (FEEL evaluate: '3').
			table inputs with: values do: [ :input :value | bindings at: input plainName put: value ].
			run := DMNRun new.
			table valueIn: (FEELScope run: run bindings: bindings).
			result := run tables first.
			result inputs asArray = values ifTrue: [ results add: result ] ].
	^ results
]

{ #category : 'private' }
DMNAnalysisTest >> table: aBlock [

	| table |
	table := DMNDecisionTable new.
	aBlock value: table.
	^ table
]

{ #category : 'tests' }
DMNAnalysisTest >> testAllowedValues [
	"Only the values that an input can have need a rule."

	| table |
	table := self table: [ :new |
			         new
				         input: 'Size' type: 'string';
				         output: 'Price';
				         rule: #( '"S"' ) gives: #( '5' );
				         rule: #( '"M"' ) gives: #( '6' ) ].
	self assert: table faults: #( 'no rule covers: Size not("M", "S")' ) doubts: #(  ).
	table inputs first values: '"S", "M", "L"'.
	self assert: table faults: #( 'no rule covers: Size "L"' ) doubts: #(  ).
	table inputs first values: '"S", "M"'.
	self assert: table faults: #(  ) doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testAnyPolicyComparesTheResults [

	self
		assert: (self table: [ :table |
					 table
						 hitPolicy: 'ANY';
						 input: 'Age' type: 'number';
						 output: 'Price';
						 rule: #( '< 18' ) gives: #( '5' );
						 rule: #( '-' ) gives: #( '5.0' );
						 rule: #( '3' ) gives: #( '6' );
						 rule: #( '> 50' ) gives: #( '2 * Age' ) ])
		faults: #( 'rules 1 and 3 overlap: Age 3' 'rules 2 and 3 overlap: Age 3' )
		doubts: #( 'perhaps rules 2 and 4 overlap: Age > 50. They may give different results' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testCellThatNeedsMoreThanItsInput [
	"What depends on such a cell is a doubt. The rest is decided."

	self
		assert: (self table: [ :table |
					 table
						 input: 'Age' type: 'number';
						 output: 'Price';
						 rule: #( '< limit' ) gives: #( '5' );
						 rule: #( '[18..65]' ) gives: #( '10' );
						 rule: #( '65' ) gives: #( '8' ) ])
		faults: #( 'rules 2 and 3 overlap: Age 65' )
		doubts: #( 'rules 1 and 2 may overlap. It depends on the cell `< limit` of rule 1, Age'
			   'rules 1 and 3 may overlap. It depends on the cell `< limit` of rule 1, Age'
			   'perhaps no rule covers: Age < 18, > 65. It depends on the cell `< limit` of rule 1, Age' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testCompleteTable [

	self
		assert: (self table: [ :table |
					 table
						 input: 'Age' type: 'number';
						 input: 'Member' type: 'boolean';
						 output: 'Price';
						 rule: #( '< 18' '-' ) gives: #( '5' );
						 rule: #( '>= 18' 'true' ) gives: #( '8' );
						 rule: #( '>= 18' 'false' ) gives: #( '10' ) ])
		faults: #(  )
		doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testComputedInput [
	"Nobody knows here whether an even number is ever 1."

	self
		assert: (self table: [ :table |
					 table
						 input: 'modulo(Age, 2)' type: 'number';
						 output: 'Even';
						 rule: #( '0' ) gives: #( 'true' );
						 rule: #( '1' ) gives: #( 'false' ) ])
		faults: #(  )
		doubts: #( 'perhaps no rule covers: modulo(Age, 2) not(0, 1). modulo(Age, 2) is computed, and may never have these values' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testDatesWithNothingBetween [
	"There is no date between two days that follow each other."

	self
		assert: (self table: [ :table |
					 table
						 input: 'Day' type: 'date';
						 output: 'Open';
						 rule: #( '<= date("2024-01-01")' ) gives: #( 'true' );
						 rule: #( '@"2024-01-02"' ) gives: #( 'true' );
						 rule: #( '>= date("2024-01-05")' ) gives: #( 'false' ) ])
		faults: #( 'no rule covers: Day (@"2024-01-02"..@"2024-01-05")' )
		doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testDefaultCoversTheRest [

	| table |
	table := self table: [ :new |
			         new
				         input: 'Age' type: 'number';
				         output: 'Price';
				         rule: #( '< 18' ) gives: #( '5' ) ].
	table outputs first default: (DMNLiteral new
			 text: '10';
			 yourself).
	self assert: table faults: #(  ) doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testDurationsOfAPartOfASecond [

	| table |
	table := self table: [ :new |
			         new
				         input: 'Delay' type: 'days and time duration';
				         output: 'Result'.
			         new
				         rule: #( '> duration("PT0S")' ) gives: #( '"late"' );
				         rule: #( '<= duration("PT0S")' ) gives: #( '"in time"' ) ].
	self assert: table faults: #(  ) doubts: #(  ).
	#( '@"PT0.9S"' 'late' '@"PT0S"' 'in time' '@"-PT0.5S"' 'in time' ) pairsDo: [ :delay :result |
		self assert: (table runWith: { ('Delay' -> (FEEL evaluate: delay)) }) value equals: result ]
]

{ #category : 'tests' }
DMNAnalysisTest >> testGap [

	| table fault |
	table := self table: [ :new |
			         new
				         input: 'Age' type: 'number';
				         input: 'Member' type: 'boolean';
				         output: 'Price';
				         rule: #( '< 18' '-' ) gives: #( '5' );
				         rule: #( '> 18' 'true' ) gives: #( '8' );
				         rule: #( '>= 65' 'false' ) gives: #( '7' ) ].
	self assert: table faults: #( 'no rule covers: Age 18' 'no rule covers: Age (18..65), Member false' ) doubts: #(  ).
	fault := table faults last.
	self assert: fault isGap.
	self assertCollection: fault cases equals: {
			('Age' -> '(18..65)').
			('Member' -> 'false') }.
	self assertEmpty: (table runWith: fault example) matches
]

{ #category : 'tests' }
DMNAnalysisTest >> testInputsThatReadTheSameValue [

	self
		assert: (self table: [ :table |
					 table
						 input: 'Age' type: 'number';
						 input: 'Age' type: 'number';
						 output: 'Price';
						 rule: #( '< 18' '-' ) gives: #( '5' );
						 rule: #( '-' '>= 18' ) gives: #( '10' ) ])
		faults: #(  )
		doubts: #( 'perhaps rules 1 and 2 overlap: Age < 18, Age >= 18. Age and Age depend on each other'
			   'perhaps no rule covers: Age >= 18, Age < 18. Age and Age depend on each other' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testLargeTable [
	"The time does not grow with the number of combinations: there are 20 to the power of 5 here."

	| table |
	table := self table: [ :new |
			         1 to: 5 do: [ :each | new input: 'Input ' , each printString type: 'number' ].
			         new output: 'Result'.
			         1 to: 100 do: [ :each |
					         | cells |
					         cells := Array new: 5 withAll: '-'.
					         cells at: 1 put: each printString.
					         cells at: each \\ 4 + 2 put: '>= ' , each printString.
					         new rule: cells gives: #( '1' ) ] ].
	self assertEmpty: table analysis overlaps.
	self assert: table analysis gaps size equals: 101
]

{ #category : 'tests' }
DMNAnalysisTest >> testNullIsACaseWhereACellSpeaksOfIt [

	self
		assert: (self table: [ :table |
					 table
						 input: 'Member' type: 'boolean';
						 input: 'Age' type: 'number';
						 output: 'Price';
						 rule: #( 'null' '< 18' ) gives: #( '5' );
						 rule: #( 'true, false' '-' ) gives: #( '10' ) ])
		faults: #( 'no rule covers: Member null, Age >= 18' )
		doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testOverlap [

	| table fault |
	table := self table: [ :new |
			         new
				         input: 'Age' type: 'number';
				         output: 'Price';
				         rule: #( '<= 18' ) gives: #( '5' );
				         rule: #( '>= 18' ) gives: #( '10' ) ].
	self assert: table faults: #( 'rules 1 and 2 overlap: Age 18' ) doubts: #(  ).
	fault := table faults first.
	self deny: fault isGap.
	self assertCollection: fault rules asArray equals: table rules asArray.
	self assertCollection: (table runWith: fault example) matchedNumbers asArray equals: #( 1 2 )
]

{ #category : 'tests' }
DMNAnalysisTest >> testOverlapThatThePolicyAllows [

	#( 'FIRST' 'COLLECT' 'RULE ORDER' ) do: [ :policy |
			self
				assert: (self table: [ :table |
							 table
								 hitPolicy: policy;
								 input: 'Age' type: 'number';
								 output: 'Price';
								 rule: #( '< 18' ) gives: #( '5' );
								 rule: #( '-' ) gives: #( '10' ) ])
				faults: #(  )
				doubts: #(  ) ]
]

{ #category : 'tests - random' }
DMNAnalysisTest >> testRandomTables [
	"The analysis finds what trying all combinations finds. Nothing is missed and nothing invented."

	| random |
	random := Random seed: 20240110.
	1 to: 1000 do: [ :index | self compareWithAllCombinations: (DMNRandomTable random: random) number: index ]
]

{ #category : 'tests' }
DMNAnalysisTest >> testTablesOfAModel [
	"A cell can use the names of the model, and a type of the model limits the values."

	| model |
	model := DMNModel named: 'Shop'.
	model addInput: 'Age' type: 'number'.
	(model addDecision: 'Price' type: 'number')
		requires: 'Age';
		expression: (self table: [ :table |
						 table
							 input: 'Age';
							 output: 'Price';
							 rule: #( '< 18' ) gives: #( '5' );
							 rule: #( '[17..65]' ) gives: #( '10' ) ]).
	self assert: model tables size equals: 1.
	self
		assertCollection: (model faults collect: [ :each | each text ] as: Array)
		equals: #( 'rules 1 and 2 overlap: Age [17..18)' 'no rule covers: Age > 65' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testTimesAtTheEndOfTheDay [
	"No time comes after 23:59:59, but some come before."

	self
		assert: (self timesWith: #( '@"12:00:00"' '@"23:59:59"' ))
		faults: #( 'no rule covers: T not(@"12:00:00", @"23:59:59")' )
		doubts: #(  ).
	self
		assert: (self timesWith: #( '@"00:00:00"' '@"23:59:59"' ))
		faults: #( 'no rule covers: T not(@"00:00:00", @"23:59:59")' )
		doubts: #(  ).
	self assert: (self timesWith: #( 'not(@"23:59:59")' '@"23:59:59"' )) faults: #(  ) doubts: #(  ).
	self assert: (self timesWith: #( '< @"12:00:00"' '[@"12:00:00"..@"23:59:59"]' )) faults: #(  ) doubts: #(  )
]

{ #category : 'tests' }
DMNAnalysisTest >> testTimesInSeveralZones [
	"A time without an offset is before the second one of the cells and after the first one, by its clock. By UTC the order is another one."

	self
		assert: (self timesWith: #( '< @"12:00:00+05:00"' '>= @"11:00:00Z"' ))
		faults: #(  )
		doubts:
			#( 'rules 1 and 2 may overlap. It depends on the cell `< @"12:00:00+05:00"` of rule 1, T (the values in the cells have no order)'
			   'perhaps no rule covers any case. It depends on the cell `< @"12:00:00+05:00"` of rule 1, T (the values in the cells have no order)' )
]

{ #category : 'tests' }
DMNAnalysisTest >> testTooManyCases [
	"The search gives up and says so."

	| table random analysis |
	random := Random seed: 3.
	table := self table: [ :new |
			         1 to: 12 do: [ :each | new input: 'Input ' , each printString type: 'number' ].
			         new
				         output: 'Result';
				         hitPolicy: 'FIRST'.
			         200 timesRepeat: [
				         new rule: ((1 to: 12) collect: [ :each | '!= ' , (random nextInteger: 9) printString ]) gives: #( '1' ) ] ].
	analysis := table analysis.
	self assert: analysis faults size + analysis doubts size <= (DMNAnalysis maximumFindings + 1).
	self denyEmpty: analysis doubts
]

{ #category : 'tests' }
DMNAnalysisTest >> testValuesOfSeveralTypes [

	self
		assert: (self table: [ :table |
					 table
						 input: 'Code';
						 output: 'Price';
						 rule: #( '1' ) gives: #( '5' );
						 rule: #( '"one"' ) gives: #( '5' ) ])
		faults: #(  )
		doubts: #( 'rules 1 and 2 may overlap. It depends on the cell `1` of rule 1, Code (the cells hold values of several types)'
			   'perhaps no rule covers any case. It depends on the cell `1` of rule 1, Code (the cells hold values of several types)' )
]

{ #category : 'private' }
DMNAnalysisTest >> timesWith: someCells [

	^ self table: [ :table |
			  table
				  input: 'T' type: 'time';
				  output: 'Result'.
			  someCells do: [ :each | table rule: { each } gives: #( '1' ) ] ]
]
