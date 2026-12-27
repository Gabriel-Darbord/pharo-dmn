import java.math.BigDecimal;
import java.math.MathContext;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import org.kie.dmn.feel.FEEL;
import org.kie.dmn.feel.lang.impl.FEELBuilder;
import org.kie.dmn.feel.lang.types.impl.ComparablePeriod;
import org.kie.dmn.feel.runtime.FEELFunction;
import org.kie.dmn.feel.runtime.Range;

/**
 * Evaluates the expressions of a file, one in each line, and writes the value of each into a line of another file.
 * DMNJudge, on the side of Pharo, writes its values in the same form.
 */
public class Judge {

    public static void main(String[] arguments) throws Exception {
        List<String> expressions = Files.readAllLines(Path.of(arguments[0]), StandardCharsets.UTF_8);
        List<String> values = new ArrayList<>();
        FEEL feel = FEELBuilder.builder().build();
        for (String expression : expressions) {
            values.add(valueOf(feel, expression));
        }
        Files.write(Path.of(arguments[1]), values, StandardCharsets.UTF_8);
    }

    private static String valueOf(FEEL feel, String expression) {
        try {
            StringBuilder text = new StringBuilder();
            write(feel.evaluate(expression), text);
            return text.toString();
        } catch (Throwable problem) {
            return "!" + problem.getClass().getSimpleName();
        }
    }

    private static void write(Object value, StringBuilder text) {
        if (value == null) {
            text.append("null");
        } else if (value instanceof String string) {
            quote(string, text);
        } else if (value instanceof BigDecimal number) {
            writeNumber(number, text);
        } else if (value instanceof Number number) {
            writeNumber(new BigDecimal(number.toString()), text);
        } else if (value instanceof Map<?, ?> map) {
            writeContext(map, text);
        } else if (value instanceof Collection<?> list) {
            String separator = "[";
            for (Object each : list) {
                text.append(separator);
                write(each, text);
                separator = ", ";
            }
            text.append(list.isEmpty() ? "[]" : "]");
        } else if (value instanceof Range range) {
            text.append(range.getLowBoundary() == Range.RangeBoundary.CLOSED ? "[" : "(");
            writeEnd(range.getLowEndPoint(), text);
            text.append("..");
            writeEnd(range.getHighEndPoint(), text);
            text.append(range.getHighBoundary() == Range.RangeBoundary.CLOSED ? "]" : ")");
        } else if (value instanceof Duration duration) {
            text.append("seconds ");
            writeNumber(BigDecimal.valueOf(duration.getSeconds()).add(BigDecimal.valueOf(duration.getNano(), 9)), text);
        } else if (value instanceof ComparablePeriod period) {
            text.append("months ").append(ComparablePeriod.toTotalMonths(period));
        } else if (value instanceof FEELFunction) {
            text.append("function");
        } else if (value instanceof Boolean) {
            text.append(value);
        } else {
            writeTemporal(value.toString(), text);
        }
    }

    /** The end that a comparison such as (< 7) leaves open has an object of its own here, and no value in the standard. */
    private static void writeEnd(Object end, StringBuilder text) {
        write(end == null || end.toString().equals("undefined") ? null : end, text);
    }

    /** Nobody asks for more than 30 digits: the standard leaves the last ones of 34 open. */
    private static void writeNumber(BigDecimal number, StringBuilder text) {
        BigDecimal rounded = number.round(new MathContext(30));
        text.append(rounded.signum() == 0 ? "0" : rounded.stripTrailingZeros().toPlainString());
    }

    /** Java leaves out seconds that are zero, and writes an offset before the name of a zone and a plus before a long year. */
    private static void writeTemporal(String value, StringBuilder text) {
        text.append(value.replaceFirst("^\\+", "").replaceFirst("(?:Z|[+-][\\d:]+)\\[(.*)\\]$", "@$1").replaceFirst("^((?:.*T)?\\d\\d:\\d\\d)(?!:)", "$1:00").replaceFirst("(:\\d\\d\\.\\d*?)0+(?!\\d)", "$1"));
    }

    private static void writeContext(Map<?, ?> map, StringBuilder text) {
        Map<String, Object> sorted = new TreeMap<>();
        map.forEach((key, value) -> sorted.put(key.toString(), value));
        String separator = "{";
        for (Map.Entry<String, Object> each : sorted.entrySet()) {
            text.append(separator);
            quote(each.getKey(), text);
            text.append(": ");
            write(each.getValue(), text);
            separator = ", ";
        }
        text.append(sorted.isEmpty() ? "{}" : "}");
    }

    private static void quote(String string, StringBuilder text) {
        text.append('"').append(string.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")).append('"');
    }
}
