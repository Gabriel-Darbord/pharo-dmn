"
I test how a model is read from XML, and how a wrong one is refused with the element named.
"
Class {
	#name : 'DMNReaderTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-Model',
	#package : 'DMN-Tests',
	#tag : 'Model'
}

{ #category : 'asserting' }
DMNReaderTest >> assert: aString isRefusedWith: aText [
	"The text gives an error of my own, and it names what is wrong."

	[ DMNModel fromString: aString ]
		on: DMNError
		do: [ :error | ^ self assert: error messageText equals: aText ].
	self fail: 'The model was read'
]

{ #category : 'helpers' }
DMNReaderTest >> decisionWith: aString [

	^ self xmlWith: ('<decision name="Price" id="_1"><variable name="Price"/>{1}</decision>' format: { aString })
]

{ #category : 'tests' }
DMNReaderTest >> testDocumentTypeIsRefused [
	"A document type can name files and can grow to fill the memory."

	self
		assert: '<!DOCTYPE d [<!ENTITY a "b">]>' , (self xmlWith: '')
		isRefusedWith: 'the model: The XML holds a document type, and I read none'
]

{ #category : 'tests' }
DMNReaderTest >> testEveryVersion [

	#( 'http://www.omg.org/spec/DMN/20180521/MODEL/' '1.2' 'https://www.omg.org/spec/DMN/20191111/MODEL/'
	   '1.3' 'https://www.omg.org/spec/DMN/20211108/MODEL/' '1.4' 'https://www.omg.org/spec/DMN/20230324/MODEL/'
	   '1.5' ) pairsDo: [ :namespace :version |
			| model |
			model := DMNModel fromString: ('<definitions xmlns="{1}" name="m" namespace="urn:m"/>' format: { namespace }).
			self assert: model version equals: version ]
]

{ #category : 'tests' }
DMNReaderTest >> testImport [

	| shop money |
	money := '<definitions xmlns="https://www.omg.org/spec/DMN/20191111/MODEL/" name="money" namespace="urn:money"><itemDefinition name="tMoney"><typeRef>number</typeRef><allowedValues><text>&gt;= 0</text></allowedValues></itemDefinition><decision name="Rate" id="_r"><variable name="Rate"/><literalExpression><text>2</text></literalExpression></decision></definitions>'.
	shop := self xmlWith:
		        '<import name="money" namespace="urn:money" importType="https://www.omg.org/spec/DMN/20191111/MODEL/"/><decision name="Price" id="_1"><variable name="Price" typeRef="money.tMoney"/><informationRequirement><requiredDecision href="urn:money#_r"/></informationRequirement><literalExpression><text>money.Rate * 5</text></literalExpression></decision>'.
	self assert: ((DMNModel fromString: shop imports: { money }) evaluate: 'Price' with: {  }) equals: 10.
	self assert: shop isRefusedWith: 'the import money: I do not find the model with the namespace urn:money'
]

{ #category : 'tests' }
DMNReaderTest >> testImportFromTheFolderOfTheModel [

	| folder |
	folder := FileSystem memory root.
	folder / 'a.dmn' writeStreamDo: [ :stream |
		stream << (self xmlWith: '<import name="b" namespace="urn:b" importType="https://www.omg.org/spec/DMN/20191111/MODEL/"/>') ].
	folder / 'b.dmn' writeStreamDo: [ :stream |
		stream << '<definitions xmlns="https://www.omg.org/spec/DMN/20191111/MODEL/" name="b" namespace="urn:b"/>' ].
	self
		assertCollection: ((DMNModel fromFile: folder / 'a.dmn') allModels collect: [ :each | each name ])
		hasSameElements: #( 'm' 'b' )
]

{ #category : 'tests' }
DMNReaderTest >> testTextThatIsNoModel [

	self assert: '<a/>' isRefusedWith: 'the model: The first element must be definitions, and not a'.
	self
		assert: '<definitions xmlns="urn:other" name="m"/>'
		isRefusedWith: 'the model: I read DMN 1.2 to 1.5, and the namespace of this text is urn:other'.
	self should: [ DMNModel fromString: 'hello' ] raise: DMNError.
	self should: [ DMNModel fromString: '' ] raise: DMNError
]

{ #category : 'tests' }
DMNReaderTest >> testWrongElementIsNamed [

	self assert: (self xmlWith: '<nonsense/>') isRefusedWith: 'the model m: The element nonsense does not belong there'.
	self assert: (self xmlWith: '<decision id="_1"/>') isRefusedWith: 'the decision: The element decision has no name'.
	self
		assert: (self xmlWith: '<decision name="a" id="_1"/><decision name="b" id="_1"/>')
		isRefusedWith: 'the decision b: The id _1 belongs to the decision a already'
]

{ #category : 'tests' }
DMNReaderTest >> testWrongExpressionIsAProblem [
	"The rest of the model still runs."

	| model |
	model := DMNModel fromString: (self decisionWith: '<literalExpression><text>1 +</text></literalExpression>').
	self assert: model problems size equals: 1.
	self
		assert: model problems first printString
		equals: 'the literal expression in the decision Price: The expression ends too early, at character 4 of 1 +'.
	self assert: (model evaluate: 'Price' with: {  }) equals: nil
]

{ #category : 'tests' }
DMNReaderTest >> testWrongKindOfRequirementIsNamed [

	#( '<requiredDecision href="#_2"/>' 'It requires the input data Age as a decision'
	   '<requiredInput href="#_3"/>' 'It requires the decision Tax as input data'
	   '<requiredInput href="#_2"/><requiredDecision href="#_3"/>' 'The element informationRequirement requires two things at once' )
		pairsDo: [ :requirement :problem |
				self
					assert: (self xmlWith:
							 ('<inputData name="Age" id="_2"><variable name="Age"/></inputData><decision name="Tax" id="_3"><variable name="Tax"/></decision><decision name="Price" id="_1"><variable name="Price"/><informationRequirement>{1}</informationRequirement></decision>'
								  format: { requirement }))
					isRefusedWith: 'the decision Price: ' , problem ]
]

{ #category : 'tests' }
DMNReaderTest >> testWrongReferenceIsNamed [

	self
		assert: (self decisionWith: '<informationRequirement><requiredInput href="#nope"/></informationRequirement>')
		isRefusedWith: 'the decision Price: There is no element for the reference #nope'.
	self
		assert: (self decisionWith: '<informationRequirement><requiredDecision href="#_1"/></informationRequirement>')
		isRefusedWith: 'the decision Price: It needs its own value, over Price'.
	self
		assert: (self xmlWith: '<decision name="Price" id="_1"><variable name="Price" typeRef="tMoney"/></decision>')
		isRefusedWith: 'the decision Price: There is no type tMoney'
]

{ #category : 'tests' }
DMNReaderTest >> testWrongTableIsNamed [

	self
		assert: (self decisionWith: '<decisionTable hitPolicy="BEST"><output/></decisionTable>')
		isRefusedWith:
		'the decision table in the decision Price: The hitPolicy is BEST, and must be one of UNIQUE, FIRST, PRIORITY, ANY, COLLECT, RULE ORDER, OUTPUT ORDER'.
	self
		assert: (self decisionWith:
				 '<decisionTable><input id="i"><inputExpression><text>1</text></inputExpression></input><output/><rule id="r"><outputEntry><text>1</text></outputEntry></rule></decisionTable>')
		isRefusedWith: 'rule 1 in the decision table in the decision Price: It has 0 conditions for 1 inputs'
]

{ #category : 'helpers' }
DMNReaderTest >> xmlWith: aString [

	^ '<definitions xmlns="https://www.omg.org/spec/DMN/20191111/MODEL/" name="m" namespace="urn:m">{1}</definitions>' format:
		  { aString }
]
