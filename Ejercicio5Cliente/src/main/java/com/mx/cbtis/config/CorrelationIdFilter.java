package com.mx.cbtis.config;

import java.io.IOException;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Filtro de observabilidad y trazabilidad distribuida (Correlation ID) para el Frontend.
 * Propaga X-Correlation-Id en encabezados y logs estructurados para correlacionar peticiones.
 */
@Component
public class CorrelationIdFilter implements Filter {

	public static final String CORRELATION_HEADER = "X-Correlation-Id";
	private static final Logger LOGGER = LoggerFactory.getLogger(CorrelationIdFilter.class);

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest httpReq = (HttpServletRequest) request;
		HttpServletResponse httpRes = (HttpServletResponse) response;
		String correlationId = httpReq.getHeader(CORRELATION_HEADER);
		if (correlationId == null || correlationId.isBlank()) {
			correlationId = UUID.randomUUID().toString();
		}
		MDC.put("correlationId", correlationId);
		httpRes.setHeader(CORRELATION_HEADER, correlationId);
		long start = System.currentTimeMillis();
		try {
			chain.doFilter(request, response);
		} finally {
			long durationMs = System.currentTimeMillis() - start;
			LOGGER.info("traceId={} service=frontend method={} uri={} status={} durationMs={}",
					correlationId, httpReq.getMethod(), httpReq.getRequestURI(), httpRes.getStatus(), durationMs);
			MDC.remove("correlationId");
		}
	}
}
